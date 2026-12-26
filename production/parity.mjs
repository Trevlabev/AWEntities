import fs from 'node:fs';import {pathToFileURL} from 'node:url';import path from 'node:path';
const c=await import(pathToFileURL(path.resolve('../reference/work/core.mjs')));
const fixtures=[];
for(const starter of c.starters){
 let g=c.makeGame();c.chooseStarter(g,starter);c.beginBattle(g,'AWE-010',{trainer:true,kind:'training',field:'Harmonic Chamber'});
 let actions=['Guard','Observe','Disrupt',g.party[0].moves[0],g.party[0].moves[0],g.party[0].moves[0]],states=[];
 for(const action of actions){if(!g.battle)break;c.battleAction(g,'move',action,()=>0);states.push({action,ally:g.party[0].hp,enemy:g.battle?.enemy.hp??null,turn:g.battle?.turn??null,credits:g.credits,training:!!g.flags.training});}
 fixtures.push({starter,states});
}
fs.writeFileSync('data/parity.json',JSON.stringify(fixtures));
