const assert=require('node:assert/strict'),fs=require('fs'),vm=require('vm');
const path=require('node:path');
const docs=process.argv[2]||path.resolve(__dirname,'../../docs');
const html=fs.readFileSync(path.join(docs,'play.html'),'utf8');
const script=html.match(/<script>\s*\(function\(\)\{\s*const safe=[\s\S]*?<\/script>/)[0].replace(/^<script>|<\/script>$/g,'');
function harness(url,w,h,dpr){
  let focus=0,blur=0, listeners={};
  const canvas={inert:false,blur(){blur++},addEventListener(type,fn){listeners[type]=fn}};
  const overlay={hidden:true},safeLink={focus(){focus++}},reloadLink={};
  const els={canvas,'graphics-recovery':overlay,'graphics-recovery-safe':safeLink,'graphics-recovery-reload':reloadLink};
  const window={innerWidth:w,innerHeight:h,devicePixelRatio:dpr};
  vm.runInNewContext(script,{window,URL,URLSearchParams,location:new URL(url),document:{getElementById:id=>els[id]}});
  return {window,canvas,overlay,safeLink,reloadLink,listeners,counts:()=>[focus,blur]};
}
let count=0;
for(const safe of [false,true])for(const [w,h,dpr] of [[3840,2160,1],[1920,1080,2],[1440,900,2],[1366,768,1],[800,450,1],[390,844,3],[7680,4320,1],[1,1,1]]) {
  const x=harness('https://awentities.online/play.html?case=keep'+(safe?'&graphics=safe':''),w,h,dpr);
  const r=x.window.awGraphicsScale(dpr),a=Math.floor(w*r),b=Math.floor(h*r);
  assert(r>0&&r<=dpr);assert(a<=(safe?1280:1920));assert(b<=(safe?800:1200));assert(a*b<=(safe?921600:2073600));assert(!x.window.awGraphicsLost&&x.overlay.hidden);
  if(w===800&&h===450) assert.equal(r,1);
  assert.equal(new URL(x.safeLink.href).origin,'https://awentities.online');
  assert.equal(new URL(x.safeLink.href).searchParams.get('case'),'keep');
  assert.equal(new URL(x.safeLink.href).searchParams.get('graphics'),'safe');
  let prevented=0;let ev={preventDefault(){prevented++}};
  x.listeners.webglcontextlost(ev); x.window.awHandleGraphicsLoss(ev);
  assert.equal(prevented,2);assert(x.window.awGraphicsLost&&!x.overlay.hidden&&x.canvas.inert);assert.deepEqual(x.counts(),[1,1]);
  assert(!/localStorage|indexedDB|sessionStorage|\.clear\(/.test(script));
  count++;
}
const engineName=html.match(/<script src="(engine-loader\.[a-f0-9]+\.js)">/)[1];
const js=fs.readFileSync(path.join(docs,engineName),'utf8'); assert(js.includes('window.awGraphicsScale(natural)'));assert(js.includes('window.awHandleGraphicsLoss(ev)'));assert(!js.includes('alert("WebGL context lost'));
assert(html.includes('if(!window.awGraphicsLost)window.awStageMedia(engine)'));
console.log('PASS: '+count+' viewport/DPR and context-loss cases; idempotent recovery, existing URL parameters, storage untouched, existing engine handler replaced.');
