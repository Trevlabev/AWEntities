// First-party AWEntities transport: immutable, verified parts only.
// Bounded retries never accept a broken hash or bypass an access denial.
export function makePartFetcher({fetchPart, base, digest, pause = ms => new Promise(r => setTimeout(r, ms)), now = Date.now, timeoutMs = 25000, maxAttempts = 3, maxWaitMs = 10000}) {
 const transient = new Set([408, 429, 500, 502, 503, 504]);
 const hex = b => Array.from(new Uint8Array(b), x => x.toString(16).padStart(2, "0")).join("");
 function retryDelay(response, attempt) {
  const raw = response?.headers?.get("Retry-After");
  if (raw) {
   const parsed = /^\d+$/.test(raw.trim()) ? Number(raw.trim()) * 1000 : Date.parse(raw) - now();
   if (Number.isFinite(parsed)) return Math.max(0, parsed);
  }
  return 250 * 2 ** attempt;
 }
 return async function checked(part) {
  let last;
  for (let attempt = 0; attempt < maxAttempts; attempt++) {
   const controller = new AbortController();
   const timer = setTimeout(() => controller.abort(), timeoutMs);
   let response, retryable = true;
   try {
    response = await fetchPart(new URL(part.name, base), {
     credentials: "same-origin", cache: attempt ? "reload" : "force-cache", signal: controller.signal,
    });
    if (!response.ok) {
     retryable = transient.has(response.status);
     throw Error("Missing game part " + part.name + " (" + response.status + ")");
    }
    const bytes = new Uint8Array(await response.arrayBuffer());
    if (bytes.length !== part.size || hex(await digest("SHA-256", bytes)) !== part.sha256) {
     throw Error("Invalid game part " + part.name);
    }
    return bytes;
   } catch (e) {
    last = e;
    if (!retryable || attempt + 1 === maxAttempts) throw e;
   } finally { clearTimeout(timer); }
   const wait = retryDelay(response, attempt);
   if (wait > maxWaitMs) throw last; // respect a long server-directed delay rather than retrying early
   await pause(wait);
  }
  throw last;
 };
}

export async function readOrderedParts(parts, checked, parallel = 8) {
 if (!Number.isInteger(parallel) || parallel < 1) throw TypeError("Invalid part concurrency");
 const ordered = new Array(parts.length);
 let next = 0, failed = false, error;
 async function worker() {
  while (!failed) {
   const i = next++;
   if (i >= parts.length) return;
   try { ordered[i] = await checked(parts[i]); }
   catch (e) { if (!failed) { failed = true; error = e; } }
  }
 }
 await Promise.all(Array.from({length: Math.min(parallel, parts.length)}, worker));
 if (failed) throw error;
 return ordered;
}
