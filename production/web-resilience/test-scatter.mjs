import fs from 'node:fs/promises';
import crypto from 'node:crypto';
import vm from 'node:vm';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
const {reconstructVerifiedPack,createScatterPlan}=vm.runInThisContext(await fs.readFile(fileURLToPath(new URL('./scatter.js', import.meta.url)),'utf8')+'\n;({reconstructVerifiedPack,createScatterPlan})');
const cases=process.argv.slice(2);
const tiny={size:9,base:{size:4},literalSize:4,segments:[['data',1,3],['base',0,4],['data',0,2]]};const target=new Uint8Array(9),plan=createScatterPlan(tiny,target);plan.data.write(Uint8Array.from([50,51]));plan.data.write(Uint8Array.from([52,53]));plan.base.write(Uint8Array.from([10,11,12,13]));assert.equal(plan.base.finish()+plan.data.finish(),9);assert.deepEqual([...target],[51,52,53,10,11,12,13,50,51]);assert.throws(()=>createScatterPlan({...tiny,segments:[['base',3,6],['data',0,3]]},target));assert.throws(()=>createScatterPlan({...tiny,size:9,segments:[['base',0,4]]},target));
console.log('PASS synthetic split/overlap and invalid destination/source bounds');
for(const root of cases){
  const {pack}=JSON.parse(await fs.readFile(root+'/parts-manifest.json','utf8'));let peak=0,peakExternal=0,read=0,peakConcurrent=0,concurrent=0,count=0;
  const sample=()=>{const m=process.memoryUsage();peak=Math.max(peak,m.rss);peakExternal=Math.max(peakExternal,m.external);};
  const checked=async p=>{concurrent++;peakConcurrent=Math.max(concurrent,peakConcurrent);try {const data=await fs.readFile(root+'/'+p.name);assert.equal(data.length,p.size);assert.equal(crypto.createHash('sha256').update(data).digest('hex'),p.sha256);read+=data.length;count++;sample();return new Uint8Array(data.buffer,data.byteOffset,data.byteLength);}finally{concurrent--;}};
  const start=Date.now();const buffer=await reconstructVerifiedPack(pack,checked,(done,total)=>{assert(done<=total);sample();});
  const actual=crypto.createHash('sha256').update(new Uint8Array(buffer)).digest('hex');assert.equal(actual,pack.sha256);assert.equal(buffer.byteLength,pack.size);sample();console.log(JSON.stringify({root,sha256:actual,bytes:buffer.byteLength,parts:count,downloaded:read,peakConcurrent,peakRSS:peak,peakExternal,elapsedMS:Date.now()-start}));assert(peakConcurrent<=4);
}
