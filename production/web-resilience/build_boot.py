from pathlib import Path
import sys, hashlib, json, re, shutil
src=Path(sys.argv[1]);dst=Path(sys.argv[2]);dst.mkdir(parents=True,exist_ok=True)
# hardlinks for byte-identical base, wasm and CDN files; changed outputs written to new paths
for file in src.iterdir():
 if file.is_file() and not (dst/file.name).exists():
  (dst/file.name).hardlink_to(file.resolve())
original_html=(src/'index.html').read_text()
old_name=re.search(r'<script src="(pack-loader\.[a-f0-9]+\.js)">',original_html).group(1)
old=(src/old_name).read_text()
prefix=old[:old.index('async function readOrderedParts')]
prefix+='\n'+Path(__file__).with_name('scatter.js').read_text()
# retain checked retries and exact WASM transport, no huge concatenated literals
suffix=r'''
 const checked = makePartFetcher({fetchPart:fetchNative,base,digest:crypto.subtle.digest.bind(crypto.subtle)});
 // The engine takes ownership of the only final pack allocation. Do not retain it in globals.
 window.awPreparePack = onProgress => reconstructVerifiedPack(patch,checked,onProgress);
 const stream = (mime,size,produce)=>new Response(new ReadableStream({
   async start(c){let total=0;try{await produce(bytes=>{if(bytes.length){total+=bytes.length;c.enqueue(bytes)}});if(total!==size)throw Error("Game payload length mismatch");c.close()}catch(e){c.error(e);}}
 }),{status:200,headers:{"Content-Type":mime,"Content-Length":String(size)}});
 window.fetch=function(input,init){
  const u=new URL(typeof input==="string"||input instanceof URL?input:input.url,document.baseURI);
  if(u.origin!==base.origin||!u.pathname.startsWith(base.pathname)||(init&&init.method&&init.method!=="GET"))return fetchNative(input,init);
  const key=u.pathname.slice(base.pathname.length);
  if(key==="index.wasm")return Promise.resolve(stream("application/wasm",wasm.size,async send=>{for await(const bytes of orderedPartStream(wasm.parts,checked,4))send(bytes)}));
  return fetchNative(input,init);
 };
})();
'''
loader=prefix+suffix
def sha(data):return hashlib.sha256(data).hexdigest()
new_loader='pack-loader.'+sha(loader.encode())[:12]+'.js';(dst/new_loader).write_text(loader)
# Godot's bundled generated MEMFS supports canOwn. For the exact initial immutable PCK preload
# take ownership rather than cloning its ArrayBuffer; leave every other FS operation unchanged.
engine=(src/'index.js').read_text();old_copy='FS.writeFile(path,new Uint8Array(buffer))'
assert engine.count(old_copy)==1
engine=engine.replace(old_copy,'FS.writeFile(path,new Uint8Array(buffer),{canOwn:path==="index.pck"&&buffer instanceof ArrayBuffer})')
new_engine='engine-loader.'+sha(engine.encode())[:12]+'.js';(dst/new_engine).write_text(engine)
html=original_html.replace(old_name,new_loader).replace('<script src="index.js"></script>',f'<script src="{new_engine}"></script>')
html=html.replace('#status-progress {\n\tbottom: 10%;','#status-caption { position:absolute; bottom:5%; width:100%; color:#e8e2d6; text-align:center; font:14px system-ui,sans-serif; padding:0 12px; box-sizing:border-box; }\n#status-progress {\n\tbottom: 10%;')
html=html.replace('<progress id="status-progress"></progress>','<progress id="status-progress" aria-label="Game loading progress"></progress>\n<div id="status-caption" role="status" aria-live="off"></div>')
html=html.replace("const statusNotice = document.getElementById('status-notice');","const statusNotice = document.getElementById('status-notice');\n\tconst statusCaption = document.getElementById('status-caption');")
html=html.replace("statusNotice.style.display = mode === 'notice' ? 'block' : 'none';","statusNotice.style.display = mode === 'notice' ? 'block' : 'none';\n\t\tstatusCaption.style.display = mode === 'progress' ? 'block' : 'none';")
old_start="""engine.startGame({
			'onProgress': function (current, total) {
				if (current > 0 && total > 0) {
					statusProgress.value = current;
					statusProgress.max = total;
				} else {
					statusProgress.removeAttribute('value');
					statusProgress.removeAttribute('max');
				}
			},
		}).then(() => {
			setStatusMode('hidden');
		}, displayFailureNotice);"""
new_start="""(async () => {
          let pack = await window.awPreparePack((downloaded,total,phase)=>{
            statusProgress.value=downloaded; statusProgress.max=total;
            const mb=x=>(x/1048576).toFixed(0);
            statusCaption.textContent=phase+" · "+mb(downloaded)+" / "+mb(total)+" MB";
          });
          statusCaption.textContent="Preparing game engine...";
          await engine.init(GODOT_CONFIG.executable);
          await engine.preloadFile(pack, "index.pck");
          pack=null;
          await engine.start({args:["--main-pack","index.pck",...GODOT_CONFIG.args]});
        })().then(() => {
          setStatusMode('hidden');
        }, err => {
          displayFailureNotice(String(err?.message||err)+". Your saved cases are unchanged. Reload to retry.");
        });"""
assert old_start in html;html=html.replace(old_start,new_start)
# replace hardlinked mutable files by unlink then write, never mutate old checkpoint.
for n,s in [('index.html',html)]:
 (dst/n).unlink();(dst/n).write_text(s)
manifest=json.loads((src/'pages-sha256.json').read_text())
manifest.pop(old_name,None)
# Original index.js held as known legacy fallback source; current HTML exclusively references new file.
manifest[new_loader]=sha((dst/new_loader).read_bytes());manifest[new_engine]=sha((dst/new_engine).read_bytes())
manifest['index.html']=sha((dst/'index.html').read_bytes())
old_manifest=dst/'pages-sha256.json';old_manifest.unlink();old_manifest.write_text(json.dumps(dict(sorted(manifest.items())),indent=2)+'\n')
print(json.dumps({'loader':new_loader,'engine':new_engine,'html_sha256':manifest['index.html'],'manifest_sha256':sha(old_manifest.read_bytes()),'files':len(manifest)+1,'old_loader':old_name}))
