// Generates a pinned native content projection from the verified original 0.18 core,
// without changing source or substituting synthetic game data.
import fs from 'node:fs';import path from 'node:path';import {pathToFileURL} from 'node:url';
const source=path.resolve(process.argv[2]||'../../reference/work'),out=path.resolve(process.argv[3]||'data');
const c=await import(pathToFileURL(path.join(source,'core.mjs')));
const {maps,mapDimensions,worldTerrain,obstacles,canWalk,entities,moves,starters,environmentStories,caseEvidence,makeGame,chooseStarter,interact,abilityFor,cases,annexPlates,relayTarget,annexReward}=c;
const primary={'Memetic':'Pulse','Patterned':'Tessellate','Astral':'Fold','Art':'Ink Lash','Mold':'Spore Veil','Threshold':'Hinge Snap','Darkness':'Night Run','Altered':'Ring Back','Entropy':'Void Touch'};
const unit=(id,level=5)=>({id,level,hp:entities[id].hp,maxHp:entities[id].hp,xp:0,moves:[primary[entities[id].affinities[0]]||'Strike','Strike','Disrupt','Guard'],pp:{}});
const themeTile={hq:'concrete',lab:'lab',forest:'pine',motel:'wood',hall:'hall',anomaly:'archive'};
const pointAsset=p=>p.asset??({annexScanner:'annex-scanner',annexWitness:'annex-custodian',annexRecord:'annex-record',annexInscription:'annex-books'}[p.id]??(p.kind==='story'?p.asset:p.kind==='npc'?'map-'+({register:'officer',briefing:'vale',rival:'rhea',clerk:'mara',benediction:'benediction',occupant:'occupant',annexWitness:'annex-custodian'}[p.id]||p.id.startsWith('quest-')&&'tech'||'officer'):p.kind==='pod'?'map-pod':p.kind==='wild'?p.entity+'-front':p.id==='registerClue'?'motel-register':p.id==='broadcastClue'?'motel-radio':p.id==='call'?'map-phone':p.id==='resolve'?'map-threshold':p.kind==='terminal'?'map-console':'map-files'));
const obstacleAsset=(id,x,y)=>id==='road'||id==='clearing'?(id==='road'&&x===16&&y===10?'road-barrier':id==='clearing'&&x===20&&y===8?'survey-cabin':'fir'):id==='thirteen'?(x<5||x>15?'motel-bed':y>=9?'sofa':'bookshelf'):id==='motel'?(y>=9?'sofa':x<8?'motel-desk':'bookshelf'):id==='hall'?(y>=9?'waiting-bench':'bookshelf'):id==='reception'?(y>=9?'waiting-bench':x<10?'reception-desk':'terminal-bank'):id==='lab'?(y>=9?'lab-bench':x<9?'terminal-bank':'server-bank'):id==='office'?'bookshelf':id==='service'?'electrical-bank':id==='reservoir'?'pump-motor':id==='archive'||id==='annex'?'archive-shelf':id==='orientation'?'waiting-bench':'terminal-bank';
const result={};const dialogue={};
for(const [id,m] of Object.entries(maps)){
 const d=mapDimensions(id),tiles=[],walk=[];
 for(let y=0;y<d.height;y++)for(let x=0;x<d.width;x++){let t=worldTerrain(id,x,y)||themeTile[m.theme];if(t==='bridge')t='wood';tiles.push('tile-'+t+'-'+(((x*73856093)^(y*19349663))>>>0)%4);walk.push(canWalk(id,x,y));}
 const points=m.points.map(p=>({...p,asset:pointAsset(p)}));
 result[id]={...m,...d,tiles,walk,points,obstacles:(obstacles[id]||[]).map(([x,y,w,h])=>({x,y,w,h,asset:obstacleAsset(id,x,y)}))};
 for(const p of m.points){const g=makeGame('Recruit');g.map=id;g.visited=[...new Set(['reception',id])];g.x=p.x;g.y=p.y;g.flags={register:true,orientation:true,starter:true,training:true,rival:true,deployed:true,spoke:true};if(!p.id.startsWith('starter'))chooseStarter(g,starters[1]);g.flags.spoke=true;if(p.id==='annexWitness'){g.flags.annexAccess=true;g.flags.annexInscription=true;g.flags.annexSolved=true;g.annexProgress=3;}let r=interact(g,p.id);dialogue[id+':'+p.id]={kind:r.kind,message:r.message??'',pages:r.pages??[],entity:r.id??null};}
}
const data={source:'0.18 Objects Remember',maps:result,entities,moves,starters,units:Object.fromEntries(Object.keys(entities).map(id=>[id,unit(id)])),abilities:Object.fromEntries(Object.keys(entities).map(id=>[id,abilityFor({id})])),primary,affinity:JSON.parse(fs.readFileSync(path.join(source,'data/matrix.json'))),environmentStories,caseEvidence,cases,annexPlates,relayTarget,relayInitial:[1,0,2],annexReward,dialogue,initial:makeGame('Recruit')};
fs.mkdirSync(out,{recursive:true});fs.writeFileSync(path.join(out,'reference.json'),JSON.stringify(data));
console.log('Native content projection:',Object.keys(result).length,'maps',Object.keys(entities).length,'roster members',Object.keys(environmentStories).length,'observations');
