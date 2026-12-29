/* AWEntities first-party web boot: single final PCK allocation, ordered verified source streaming.
 * The manifest's range order defines output. The input streams are consumed only once.
 */
function createScatterPlan(patch, target) {
  const limits={base:patch.base.size, data:patch.literalSize};
  const groups={base:[],data:[]};let dest=0;
  for(const segment of patch.segments) {
    const [kind,start,length]=segment;
    if(!Object.hasOwn(groups,kind)||!Number.isSafeInteger(start)||!Number.isSafeInteger(length)||start<0||length<=0||start+length>limits[kind]||dest+length>target.length) throw Error("Invalid game reconstruction range");
    groups[kind].push({start,end:start+length,dest});dest+=length;
  }
  if(dest!==target.length)throw Error("Game reconstruction length mismatch");
  function makeRouter(kind){
    const ranges=groups[kind].sort((a,b)=>a.start-b.start||a.dest-b.dest);
    const expected=ranges.reduce((s,v)=>s+v.end-v.start,0);
    let index=0,offset=0,written=0,active=[];
    return {
      write(bytes){
        const end=offset+bytes.length;
        if(end>limits[kind])throw Error("Game "+kind+" source exceeds expected size");
        active=active.filter(r=>r.end>offset);
        while(index<ranges.length&&ranges[index].start<end)active.push(ranges[index++]);
        for(const r of active){
          const a=Math.max(offset,r.start),b=Math.min(end,r.end);
          if(a<b){target.set(bytes.subarray(a-offset,b-offset),r.dest+a-r.start);written+=b-a;}
        }
        offset=end;
      },
      finish(){
        if(offset!==limits[kind]||index!==ranges.length||written!==expected)throw Error("Incomplete game "+kind+" reconstruction");
        return written;
      },
      get offset(){return offset}
    };
  }
  return {base:makeRouter("base"),data:makeRouter("data")};
}
async function* orderedPartStream(parts, checked, parallel=4){
  if(!Number.isInteger(parallel)||parallel<1)throw Error("Invalid game part concurrency");
  let next=0;const pending=new Map();
  function fill(){while(next<parts.length&&pending.size<parallel){const i=next++;pending.set(i,Promise.resolve().then(()=>checked(parts[i])).then(bytes=>({bytes}),error=>({error})));}}
  fill();
  try{
    for(let i=0;i<parts.length;i++){
      const result=await pending.get(i);pending.delete(i);
      if(result.error)throw result.error;
      fill();
      yield result.bytes;
    }
  } finally {pending.clear();}
}
async function inflateLayer(parts,checked,router,expected){
  const start=router.offset;
  const it=orderedPartStream(parts,checked,4);
  const compressed=new ReadableStream({
    async pull(controller){
      try {const {value,done}=await it.next();if(done)controller.close();else controller.enqueue(value);}
      catch(e){controller.error(e);}
    },
    cancel(){return it.return();}
  },{highWaterMark:1});
  const reader=compressed.pipeThrough(new DecompressionStream("gzip")).getReader();
  try{
    for(;;){const {value,done}=await reader.read();if(done)break;router.write(value);}
  }catch(e){await reader.cancel(e).catch(()=>{});throw e;}
  finally{reader.releaseLock();}
  if(router.offset-start!==expected)throw Error("Game update layer length mismatch");
}
async function reconstructVerifiedPack(patch,checked,onProgress=()=>{}){
  if(typeof DecompressionStream!=="function")throw Error("This browser cannot decompress the game update. Use a current browser.");
  const layers=patch.extraLayers||[], inputParts=[...patch.base.parts,...patch.deltaParts,...layers.flatMap(x=>x.parts)];
  const total=inputParts.reduce((sum,p)=>sum+p.size,0);let downloaded=0;
  const tracked=async p=>{const bytes=await checked(p);if(bytes.length!==p.size)throw Error("Game part length mismatch");downloaded+=bytes.length;onProgress(downloaded,total,"Downloading game assets");return bytes;};
  const target=new Uint8Array(patch.size), plan=createScatterPlan(patch,target);
  onProgress(0,total,"Downloading game assets");
  for await(const bytes of orderedPartStream(patch.base.parts,tracked,4))plan.base.write(bytes);
  const baseWritten=plan.base.finish();
  const initial=patch.literalSize-layers.reduce((sum,l)=>sum+l.size,0);
  if(initial<0)throw Error("Invalid game extension size");
  await inflateLayer(patch.deltaParts,tracked,plan.data,initial);
  for(const layer of layers)await inflateLayer(layer.parts,tracked,plan.data,layer.size);
  const dataWritten=plan.data.finish();
  if(baseWritten+dataWritten!==target.length||downloaded!==total)throw Error("Incomplete game package");
  onProgress(total,total,"Preparing game engine");
  return target.buffer;
}
