/* First-party GitHub Pages static split loader, no remote dependencies. */
(() => {
 const entries = {"index.wasm":{"size":32012415,"sha256":"ff9a6dd128625680e56144c68144397c3ae8118f7b4af23ade85e5adee4446e0","parts":["index.wasm.ff9a6dd12862.part0","index.wasm.ff9a6dd12862.part1","index.wasm.ff9a6dd12862.part2","index.wasm.ff9a6dd12862.part3","index.wasm.ff9a6dd12862.part4","index.wasm.ff9a6dd12862.part5","index.wasm.ff9a6dd12862.part6","index.wasm.ff9a6dd12862.part7"],"mime":"application/wasm"},"index.pck":{"size":107641384,"sha256":"2dad77cf679c1651de8d767e84438e5bd3a14be124c143ff66382e8b1e1855bd","parts":["index.pck.2dad77cf679c.part0","index.pck.2dad77cf679c.part1","index.pck.2dad77cf679c.part2","index.pck.2dad77cf679c.part3","index.pck.2dad77cf679c.part4","index.pck.2dad77cf679c.part5","index.pck.2dad77cf679c.part6","index.pck.2dad77cf679c.part7","index.pck.2dad77cf679c.part8","index.pck.2dad77cf679c.part9","index.pck.2dad77cf679c.part10","index.pck.2dad77cf679c.part11","index.pck.2dad77cf679c.part12","index.pck.2dad77cf679c.part13","index.pck.2dad77cf679c.part14","index.pck.2dad77cf679c.part15","index.pck.2dad77cf679c.part16","index.pck.2dad77cf679c.part17","index.pck.2dad77cf679c.part18","index.pck.2dad77cf679c.part19","index.pck.2dad77cf679c.part20","index.pck.2dad77cf679c.part21","index.pck.2dad77cf679c.part22","index.pck.2dad77cf679c.part23","index.pck.2dad77cf679c.part24","index.pck.2dad77cf679c.part25"],"mime":"application/octet-stream"}};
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
