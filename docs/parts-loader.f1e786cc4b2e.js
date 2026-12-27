/* First-party GitHub Pages static split loader, no remote dependencies. */
(() => {
 const entries = {"index.wasm":{"size":32012415,"sha256":"ff9a6dd128625680e56144c68144397c3ae8118f7b4af23ade85e5adee4446e0","parts":["index.wasm.ff9a6dd12862.part0","index.wasm.ff9a6dd12862.part1","index.wasm.ff9a6dd12862.part2","index.wasm.ff9a6dd12862.part3","index.wasm.ff9a6dd12862.part4","index.wasm.ff9a6dd12862.part5","index.wasm.ff9a6dd12862.part6","index.wasm.ff9a6dd12862.part7"],"mime":"application/wasm"},"index.pck":{"size":81426556,"sha256":"b171d22fec074da684d25fde8839399c70c73339930be6eaa249c55959627776","parts":["index.pck.b171d22fec07.part0","index.pck.b171d22fec07.part1","index.pck.b171d22fec07.part2","index.pck.b171d22fec07.part3","index.pck.b171d22fec07.part4","index.pck.b171d22fec07.part5","index.pck.b171d22fec07.part6","index.pck.b171d22fec07.part7","index.pck.b171d22fec07.part8","index.pck.b171d22fec07.part9","index.pck.b171d22fec07.part10","index.pck.b171d22fec07.part11","index.pck.b171d22fec07.part12","index.pck.b171d22fec07.part13","index.pck.b171d22fec07.part14","index.pck.b171d22fec07.part15","index.pck.b171d22fec07.part16","index.pck.b171d22fec07.part17","index.pck.b171d22fec07.part18","index.pck.b171d22fec07.part19"],"mime":"application/octet-stream"}};
 const fetchNative = window.fetch.bind(window);
 const base = new URL("./", document.baseURI);
 window.fetch = async function(input, init) {
  const u = new URL(typeof input === "string" || input instanceof URL ? input : input.url, document.baseURI);
  const key = u.pathname.slice(base.pathname.length);
  const e = u.origin === base.origin && u.pathname.startsWith(base.pathname) && entries[key];
  if (!e || (init && init.method && init.method !== "GET")) return fetchNative(input, init);
  let total = 0;
  const stream = new ReadableStream({
   async start(controller) {
    try {
     for (const name of e.parts) {
      const r = await fetchNative(new URL(name, base), {credentials:"same-origin"});
      if (!r.ok || !r.body) throw new Error("Missing game part "+name+" ("+r.status+")");
      const reader = r.body.getReader();
      for (;;) {
       const next = await reader.read();
       if (next.done) break;
       total += next.value.byteLength;
       controller.enqueue(next.value);
      }
     }
     if (total !== e.size) throw new Error("Game payload length mismatch");
     controller.close();
    } catch(e) { controller.error(e); }
   }
  });
  return new Response(stream,{status:200,headers:{"Content-Type":e.mime,"Content-Length":String(e.size)}});
 };
})();
