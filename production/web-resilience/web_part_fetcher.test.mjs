import {makePartFetcher, readOrderedParts} from "./web_part_fetcher.mjs";
import {test} from "node:test";
import assert from "node:assert/strict";
import {createHash} from "node:crypto";
const data=new Uint8Array([71,68,80,67,4]);
const sha=createHash("sha256").update(data).digest("hex");
const part={name:"game.part0",size:data.length,sha256:sha};
const response=(status=200,body=data,headers={})=>new Response(body,{status,headers});
function setup(outcomes) {
 const calls=[], waits=[];
 const checked=makePartFetcher({base:"https://example.test/game/",digest:crypto.subtle.digest.bind(crypto.subtle),pause:async ms=>waits.push(ms),fetchPart:async(url,opts)=>{calls.push({url:String(url),cache:opts.cache});const next=outcomes.shift();if(next instanceof Error)throw next;if(!next)throw Error("unexpected retry");return next;}});
 return {checked,calls,waits};
}
test("503 recovers on a single verified retry",async()=>{const q=setup([response(503),response()]);assert.deepEqual(await q.checked(part),data);assert.equal(q.calls.length,2);assert.equal(q.calls[1].cache,"reload");assert.deepEqual(q.waits,[250]);});
test("429 respects Retry-After",async()=>{const q=setup([response(429,data,{"Retry-After":"2"}),response()]);assert.deepEqual(await q.checked(part),data);assert.deepEqual(q.waits,[2000]);});
test("long Retry-After is not silently shortened",async()=>{const q=setup([response(429,data,{"Retry-After":"60"})]);await assert.rejects(q.checked(part),/429/);assert.equal(q.calls.length,1);assert.deepEqual(q.waits,[]);});
test("truncated and hash-invalid parts retry without admission",async()=>{const q=setup([response(200,new Uint8Array([1])),response(200,new Uint8Array([1,2,3,4,5])),response()]);assert.deepEqual(await q.checked(part),data);assert.equal(q.calls.length,3);});
test("persistent integrity error remains a failure",async()=>{const q=setup([response(200,new Uint8Array([1])),response(200,new Uint8Array([1])),response(200,new Uint8Array([1]))]);await assert.rejects(q.checked(part),/Invalid game part/);assert.equal(q.calls.length,3);});
test("access denial and missing files do not retry",async()=>{for(const status of [401,403,404]){const q=setup([response(status)]);await assert.rejects(q.checked(part),new RegExp(String(status)));assert.equal(q.calls.length,1);}});
test("network error stays bounded",async()=>{const q=setup([Error("network"),response()]);assert.deepEqual(await q.checked(part),data);assert.equal(q.calls.length,2);});
test("persistent 503 stops after three",async()=>{const q=setup([response(503),response(503),response(503)]);await assert.rejects(q.checked(part),/503/);assert.equal(q.calls.length,3);assert.deepEqual(q.waits,[250,500]);});
test("parallel reads preserve part order and cap requests",async()=>{let active=0,peak=0;const input=Array.from({length:119},(_,i)=>i);const out=await readOrderedParts(input,async i=>{peak=Math.max(peak,++active);await new Promise(r=>setTimeout(r,(i%4)+1));active--;return i*2;},8);assert.deepEqual(out,input.map(x=>x*2));assert.equal(peak,8);assert.equal(active,0);});
test("failed worker stops further reads",async()=>{const requested=[];await assert.rejects(readOrderedParts(Array.from({length:119},(_,i)=>i),async i=>{requested.push(i);if(i===3)throw Error("corrupt");await new Promise(r=>setTimeout(r,5));return i;},8),/corrupt/);assert.ok(requested.length<=8);});
test("empty group and invalid parallelism",async()=>{assert.deepEqual(await readOrderedParts([],async()=>{},8),[]);await assert.rejects(readOrderedParts([1],async()=>{},0),/Invalid part concurrency/);});
test("network timeout aborts the attempt and retries",async()=>{let calls=0;const waits=[];const get=makePartFetcher({base:"https://example.test/game/",digest:crypto.subtle.digest.bind(crypto.subtle),timeoutMs:10,pause:async ms=>waits.push(ms),fetchPart:async(url,opt)=>{if(++calls===2)return response();return new Promise((resolve,reject)=>opt.signal.addEventListener("abort",()=>reject(Error("timeout")),{once:true}));}});assert.deepEqual(await get(part),data);assert.equal(calls,2);assert.deepEqual(waits,[250]);});
test("Retry-After HTTP-date is honoured",async()=>{const now=Date.parse("2026-01-01T00:00:00Z");const waits=[];let calls=0;const get=makePartFetcher({base:"https://example.test/game/",digest:crypto.subtle.digest.bind(crypto.subtle),now:()=>now,pause:async ms=>waits.push(ms),fetchPart:async()=>++calls===1?response(503,data,{"Retry-After":"Thu, 01 Jan 2026 00:00:03 GMT"}):response()});assert.deepEqual(await get(part),data);assert.deepEqual(waits,[3000]);});

test("immutable verified parts prefer retained cache; corruption still reloads",async()=>{const q=setup([response(200,new Uint8Array([1])),response()]);assert.deepEqual(await q.checked(part),data);assert.deepEqual(q.calls.map(x=>x.cache),["force-cache","reload"]);});
