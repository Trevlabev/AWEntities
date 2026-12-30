"""Author two native map definitions and exact navigation/obstacle masks."""
from pathlib import Path
import json, collections
R=Path(__file__).resolve().parents[2]
P=R/'data/reference.json';Q=R/'data/world-art-direction.json';D=json.loads(P.read_text());A=json.loads(Q.read_text())
def point(x,y,id,label,asset,kind='story',**kw):return dict(x=x,y=y,id=id,label=label,asset=asset,kind=kind,**kw)
def door(x,y,to,tx,ty,label,gate=None):return dict(x=x,y=y,to=to,tx=tx,ty=ty,label=label,**({'gate':gate} if gate else {}))
def obstacle(x,y,w,h,asset):return dict(x=x,y=y,w=w,h=h,asset=asset)
def generate(id,name,w,h,paths,obs,points,doors,river=None):
 grid=[['pine' if x in (0,w-1) or y in (0,h-1) else 'grass' for x in range(w)] for y in range(h)]
 walk=[[0<x<w-1 and 0<y<h-1 for x in range(w)] for y in range(h)]
 for x,y,bw,bh,mat in paths:
  for j in range(y,y+bh):
   for i in range(x,x+bw):grid[j][i]=mat
 if river:
  x,y,bw,bh=river
  for j in range(y,y+bh):
   for i in range(x,x+bw):grid[j][i]='water';walk[j][i]=False
 for o in obs:
  for y in range(o['y'],o['y']+o['h']):
   for x in range(o['x'],o['x']+o['w']):walk[y][x]=False
 for p in points+doors:assert walk[p['y']][p['x']],(id,p)
 assert len({(p['x'],p['y']) for p in points+doors})==len(points+doors)
 D['maps'][id]={'name':name,'theme':'forest','objective':'Investigate the returning household object.' if id=='alder_town' else 'Observe the orchard guardian and independent marker.','width':w,'height':h,'tiles':[f'tile-{grid[y][x]}-{(x*7+y*13)%4}' for y in range(h) for x in range(w)],'walk':[walk[y][x] for y in range(h) for x in range(w)],'obstacles':obs,'points':points,'doors':doors}
 A[id]={'label':name.upper(),'ink':'#cbb58a','tint':'#a6b3a0','walls':[],'dressing':[],'zones':[],'lights':[],'atmosphere':'','battle':'clearing','floor':''}
town_points=[point(9,7,'alder-resident','ELSIE HUDSON','map-elsie','npc'),point(7,8,'alder-receipt','HOUSEHOLD TRANSFER RECEIPT','archive-folio-road'),point(11,7,'alder-current-address','CURRENT ADDRESS','alder-kettle'),point(22,8,'alder-old-address','FORMER FRONT STEP','alder-kettle'),point(26,12,'alder-theo','THEO BELL / NATURALIST','map-theo','npc'),point(4,13,'alder-rest','FIELD RECOVERY KIT','supply-cell','terminal')]
town_obs=[obstacle(4,2,6,4,'alder-house'),obstacle(13,2,6,4,'alder-house'),obstacle(21,3,5,3,'alder-foundation'),obstacle(3,15,4,3,'fir'),obstacle(10,16,3,2,'fir'),obstacle(17,15,4,3,'fir'),obstacle(26,2,4,3,'fir'),obstacle(28,15,3,2,'fir')]
generate('alder_town','Alder Basin / Orchard Lane',32,20,[(1,10,30,3,'asphalt'),(7,6,4,4,'gravel'),(15,6,4,4,'gravel'),(22,6,3,4,'gravel'),(25,12,3,3,'gravel'),(2,12,4,3,'gravel')],town_obs,town_points,[door(1,11,'operations',13,6,'DIRECTORATE FIELD TRANSFER'),door(30,11,'alder_habitat',3,12,'OLD ORCHARD','alderHabitatOpen')])
habitat_points=[point(8,13,'alder-habitat-log','HABITAT SURVEY','routework-ledger'),point(16,11,'alder-marker','INDEPENDENT MARKER','forest-survey-stake'),point(22,10,'alder-guardian','LATCHLING / ORCHARD BOUNDARY','AWE-023-front','story',entity='AWE-023'),point(15,14,'alder-rhea','AGENT RHEA','map-rhea','npc'),point(11,8,'wild-alder-sporelet','ORCHARD COLONY','AWE-013-front','wild',entity='AWE-013'),point(26,16,'wild-alder-knocket','OLD FENCE THRESHOLD','AWE-022-front','wild',entity='AWE-022')]
habitat_obs=[obstacle(2,2,7,3,'fir'),obstacle(10,2,5,3,'fir'),obstacle(17,2,5,3,'fir'),obstacle(25,2,7,3,'fir'),obstacle(3,17,4,3,'fir'),obstacle(12,19,5,3,'fir'),obstacle(22,17,4,3,'fir'),obstacle(29,8,3,7,'fir'),obstacle(19,6,5,3,'alder-foundation'),obstacle(6,7,3,3,'forest-fungal-stump')]
generate('alder_habitat','Alder Basin / Old Orchard',34,24,[(1,11,27,3,'gravel'),(14,10,4,6,'gravel'),(20,9,6,3,'gravel'),(26,12,2,6,'gravel')],habitat_obs,habitat_points,[door(1,12,'alder_town',28,11,'ORCHARD LANE')],river=(32,1,1,22))
for id in ['alder_town','alder_habitat']:
 m=D['maps'][id]; start=(3,10) if id=='alder_town' else (3,12); blocked={(p['x'],p['y']) for p in m['points']+m['doors']};reach={start};q=collections.deque([start]);w=m['width'];h=m['height']
 while q:
  x,y=q.popleft()
  for a,b in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
   if 0<=a<w and 0<=b<h and m['walk'][b*w+a] and (a,b) not in blocked and (a,b) not in reach:reach.add((a,b));q.append((a,b))
 for p in m['points']+m['doors']:assert any((p['x']+a,p['y']+b) in reach for a,b in [(1,0),(-1,0),(0,1),(0,-1)]),(id,p)
 for d in m['doors']:
  target=D['maps'][d['to']];assert target['walk'][d['ty']*target['width']+d['tx']]
  assert not any((p['x'],p['y'])==(d['tx'],d['ty']) for p in target['points']+target['doors'])
P.write_text(json.dumps(D,indent=2,ensure_ascii=False)+'\n');Q.write_text(json.dumps(A,indent=2,ensure_ascii=False)+'\n')
print('Alder Basin: 2 native maps, connected routes and tested point reachability.')
