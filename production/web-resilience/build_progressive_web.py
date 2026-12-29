"""Build the exact small-title/verified-media Godot web bootstrap from the recovered qualified parts."""
from pathlib import Path
import sys,json,hashlib,re,shutil
project=Path(__file__).resolve().parent
src=Path(sys.argv[1]);dst=Path(sys.argv[2]);core=Path(sys.argv[3]);full=Path(sys.argv[4])
dst.mkdir(parents=True,exist_ok=True)
sha=lambda data:hashlib.sha256(data).hexdigest()
# Source is the deterministic 058 media patch tree; unchanged parts only hardlinked.
for f in src.iterdir():
 if not f.is_file() or (dst/f.name).exists():continue
 if f.name in ('index.html','README.md','parts-manifest.json','pages-sha256.json'):shutil.copy2(f,dst/f.name)
 else:(dst/f.name).hardlink_to(f.resolve())
progressive=json.loads((src/'progressive-manifest.json').read_text())
media,wasm=progressive['media'],progressive['wasm']
title_data=core.read_bytes();title_hash=sha(title_data);parts=[]
for i in range(0,len(title_data),600000):
 b=title_data[i:i+600000];n=f'title-core.{title_hash[:12]}.part{i//600000}'
 (dst/n).write_bytes(b);parts.append({'name':n,'size':len(b),'sha256':sha(b)})
title={'size':len(title_data),'sha256':title_hash,'parts':parts}
# Borrow the real qualified 058 transport primitive and exact generated Godot JS.
legacy=Path(sys.argv[5]);base_html=(legacy/'index.html').read_text()
old_loader=re.search(r'pack-loader\.[0-9a-f]+\.js',base_html)[0]
old_engine=re.search(r'engine-loader\.[0-9a-f]+\.js',base_html)[0]
old=(legacy/old_loader).read_text()
prefix=old[:old.index('/* AWEntities first-party web boot')]
prefix=re.sub(r' const patch = .*?;\n',' const patch = '+json.dumps(media,separators=(',',':'))+';\n',prefix,count=1)
prefix=re.sub(r' const wasm = .*?;\n',' const wasm = '+json.dumps(wasm,separators=(',',':'))+';\n',prefix,count=1)
prefix+='\n const title = '+json.dumps(title,separators=(',',':'))+';\n'+project.joinpath('scatter.js').read_text()
suffix=r'''
 const checked = makePartFetcher({fetchPart:fetchNative,base,digest:crypto.subtle.digest.bind(crypto.subtle)});
 window.awProgressiveMedia=true;
 window.awMediaPhase="downloading";window.awMediaLoaded=0;window.awMediaTotal=0;window.awMediaError="";
 window.awPrepareTitle=async onProgress=>{
   const target=new Uint8Array(title.size);let offset=0;
   onProgress(0,title.size,"Loading launch assets");
   for await(const bytes of orderedPartStream(title.parts,checked,4)){
     if(offset+bytes.length>target.length)throw Error("Launch pack overflow");
     target.set(bytes,offset);offset+=bytes.length;onProgress(offset,title.size,"Loading launch assets");
   }
   if(offset!==title.size)throw Error("Incomplete launch pack");
   return target.buffer;
 };
 window.awStageMedia=engine=>{
   if(window.awMediaPhase==="staged"||window.awMediaPhase==="ready")return;
   let active=false;
   async function run(){
     if(active||window.awMediaPhase==="staged"||window.awMediaPhase==="ready")return;
     active=true;window.awMediaPhase="downloading";window.awMediaLoaded=0;window.awMediaError="";
     try{
       // Truncate only this immutable temporary pack on retry, never persistent user data.
       engine.copyToFS("/game-media.pck",new ArrayBuffer(0));
       let media=await reconstructVerifiedPack(patch,checked,(done,total)=>{window.awMediaLoaded=done;window.awMediaTotal=total;});
       engine.copyToFS("/game-media.pck",media);
       media=null;window.awMediaPhase="staged";
     }catch(e){
       window.awMediaError=String(e?.message||e);window.awMediaPhase="failed";console.warn("AWEntities field content paused:",window.awMediaError);
     }finally{active=false;}
   }
   window.awRetryMedia=run;void run();
 };
 const stream=(mime,size,produce)=>new Response(new ReadableStream({async start(c){let total=0;try{await produce(bytes=>{if(bytes.length){total+=bytes.length;c.enqueue(bytes)}});if(total!==size)throw Error("Engine payload length mismatch");c.close()}catch(e){c.error(e);}}}),{status:200,headers:{"Content-Type":mime,"Content-Length":String(size)}});
 window.fetch=function(input,init){
   const u=new URL(typeof input==="string"||input instanceof URL?input:input.url,document.baseURI);
   if(u.origin!==base.origin||!u.pathname.startsWith(base.pathname)||(init&&init.method&&init.method!=="GET"))return fetchNative(input,init);
   if(u.pathname.slice(base.pathname.length)==="index.wasm")return Promise.resolve(stream("application/wasm",wasm.size,async send=>{for await(const bytes of orderedPartStream(wasm.parts,checked,4))send(bytes)}));
   return fetchNative(input,init);
 };
})();
'''
loader=prefix+suffix;nloader='pack-loader.'+sha(loader.encode())[:12]+'.js';(dst/nloader).write_text(loader)
engine=(legacy/old_engine).read_text();actual='canOwn:path==="index.pck"&&buffer instanceof ArrayBuffer';replacement='canOwn:(path==="index.pck"||path==="/game-media.pck")&&buffer instanceof ArrayBuffer';assert engine.count(actual)==1;engine=engine.replace(actual,replacement)
nengine='engine-loader.'+sha(engine.encode())[:12]+'.js';(dst/nengine).write_text(engine)
html=base_html.replace(old_loader,nloader).replace(old_engine,nengine).replace('window.awPreparePack(','window.awPrepareTitle(')
needle='await engine.start({args:["--main-pack","index.pck",...GODOT_CONFIG.args]});';assert html.count(needle)==1
html=html.replace(needle,needle+'\n          window.awStageMedia(engine);')
config=json.loads(re.search(r'const GODOT_CONFIG = (.*?);\n',html).group(1));config['fileSizes']['index.pck']=len(title_data)
html=re.sub(r'const GODOT_CONFIG = .*?;\n','const GODOT_CONFIG = '+json.dumps(config,separators=(',',':'))+';\n',html,count=1)
(dst/'index.html').write_text(html)
(dst/'README.md').write_text('# AWEntities: IRREGULAR — 0.59 Alpha / ARRIVAL\n\nThe browser opens the title core first, then verifies and stages field media. Your case record remains unchanged until media is ready.\n')
full_hash=sha(full.read_bytes())
manifest={'schema':2,'version':'0.59.0-alpha','mode':'progressive','title':title,'pack':media,'wasm':wasm,'native':{'bytes':full.stat().st_size,'sha256':full_hash}}
(dst/'parts-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
files={'.nojekyll','README.md','index.html','index.js','index.audio.position.worklet.js','index.audio.worklet.js','parts-manifest.json',nloader,nengine}
files.update(p['name'] for p in title['parts']+wasm['parts']+media['base']['parts']+media['deltaParts'])
for layer in media['extraLayers']:files.update(p['name'] for p in layer['parts'])
checks={n:sha((dst/n).read_bytes()) for n in sorted(files)}
(dst/'pages-sha256.json').write_text(json.dumps(checks,indent=2)+'\n')
print(json.dumps({'title':title['size'],'title_sha256':title_hash,'media':media['size'],'media_sha256':media['sha256'],'native_sha256':full_hash,'loader':nloader,'engine':nengine,'pages':len(files)+1,'manifest_sha256':sha((dst/'pages-sha256.json').read_bytes())}))
