import assert from 'node:assert/strict';
import vm from 'node:vm';
import {readFile} from 'node:fs/promises';
import {basename,join} from 'node:path';
import {createHash} from 'node:crypto';
const [loader,parts]=process.argv.slice(2);
let active=0, peak=0, retry503=0, retryCorrupt=0, total=0; const counts=new Map();
const scope={URL,Response,ReadableStream,DecompressionStream,Blob,Uint8Array,AbortController,crypto,console,setTimeout,clearTimeout,document:{baseURI:"https://example.test/AWEntities/",getElementById:()=>null}};
scope.window={fetch:async (url,options)=>{
 const name=basename(new URL(url).pathname);const count=(counts.get(name)||0)+1;counts.set(name,count);active++;peak=Math.max(peak,active);total++;
 try {
  if(name==="index.extra.fad578372be7.part119"&&count===1){retry503++;return new Response(null,{status:503});}
  if(name==="index.pck.delta.c9a3a2daff8f.part0"&&count===1){retryCorrupt++;return new Response(new Uint8Array([1,2,3]),{status:200});}
  return new Response(await readFile(join(parts,name)),{status:200});
 }finally{active--;}
}};
vm.createContext(scope);vm.runInContext(await readFile(loader,'utf8'),scope);
const res=await scope.window.fetch(new URL("https://example.test/AWEntities/index.pck"));
const reader=res.body.getReader(); const hash=createHash("sha256");let bytes=0;
for(;;){const {done,value}=await reader.read();if(done)break;hash.update(value);bytes+=value.length;}
const actual=hash.digest('hex');assert.equal(actual,"4dc3c0b30fa44b36531a9d66b1ccb738c51c184613f3b3519bb6e17f9b266694");assert.equal(bytes,356767088);assert.equal(retry503,1);assert.equal(retryCorrupt,1);assert.equal(counts.get("index.extra.fad578372be7.part119"),2);assert.ok(peak<=8);
console.log(JSON.stringify({bytes,actual,retry503,retryCorrupt,peak,total},null,2));
