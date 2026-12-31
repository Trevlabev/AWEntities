"""Native ordinary-world chapter extension: village civic center and orchard trail.
Existing Orchard Lane/habitat map IDs, encounters, points and saves retained."""
from pathlib import Path
import json
from collections import deque
R=Path(__file__).resolve().parents[2];D=R/'data';ref=json.loads((D/'reference.json').read_text());maps=ref['maps'];profiles=json.loads((D/'world-art-direction.json').read_text())
# Human inhabited square with roads and access to four distinct buildings.
square=(38,25)
def base(w,h,rects,obstacles,theme):
 walk=[False]*(w*h)
 for x,y,ww,hh in rects:
  for yy in range(y,y+hh):
   for xx in range(x,x+ww):walk[yy*w+xx]=True
 for o in obstacles:
  for yy in range(o[1],o[1]+o[3]):
   for xx in range(o[0],o[0]+o[2]):walk[yy*w+xx]=False
 ts=[]
 for y in range(h):
  for x in range(w):
   # Roads/sidewalks are readable; separated forest floor is genuine source material.
   kind=('asphalt' if theme=='square' and 10<=y<=14 else 'concrete' if theme=='square' and walk[y*w+x] else 'gravel' if walk[y*w+x] else 'grass' if theme=='square' else 'pine')
   ts.append(f'tile-{kind}-{(x*11+y*7)%4}')
 return walk,ts
def obs(rows):return [dict(x=x,y=y,w=w,h=h,asset=a) for x,y,w,h,a in rows]
def p(id,x,y,label,asset,kind='story',w=36,h=34):return dict(id=id,x=x,y=y,label=label,asset=asset,kind=kind,width=w,height=h)
def profile(name,ink,theme='mist'):
 return dict(label=name,ink=ink,tint='#827d70',walls=[],dressing=[],zones=[],lights=[],atmosphere=theme,battle='alder-basin',floor='')
w,h=square
ob=[(4,2,7,5,'alder-post-office'),(14,2,8,5,'alder-general-store'),(28,2,7,5,'alder-public-works'),(14,18,8,5,'alder-pavilion'),(3,17,6,5,'alder-house'),(29,18,6,4,'alder-house')]
rects=[(1,8,36,9),(3,7,8,12),(13,7,10,11),(27,7,9,12),(35,10,2,5)]
walk,tiles=base(w,h,rects,ob,'square')
points=[p('alder-square-report',8,8,'COUNTY DISPATCH / TWO ADDRESSES','ordinary-designation-panel'),p('alder-square-theo',13,8,'THEO BELL / FIELD NATURALIST','map-theo','npc',24,34),p('alder-square-lena',26,8,'LENA ORTIZ / COUNTY LOG','map-lena','npc',24,34),p('alder-square-rest',9,16,'FIELD RECOVERY','alder-recovery-bag','story',17,15)]
doors=[dict(x=1,y=11,to='operations',tx=13,ty=6,label='DIRECTORATE FIELD TRANSFER',created_with='locus-alder'),dict(x=36,y=11,to='alder_town',tx=2,ty=10,label='ORCHARD LANE',created_with='locus-alder',gate='alder_square_commit')]
maps['alder_square']=dict(name='Alder Basin / Village Center',theme='forest',objective='Check the county dispatch records; speak to Theo.',width=w,height=h,tiles=tiles,walk=walk,obstacles=obs(ob),points=points,doors=doors)
profiles['alder_square']=profile('ALDER BASIN / VILLAGE CENTER','#d1c39b')
w,h=33,24
ob=[(2,2,6,4,'fir'),(3,17,6,4,'fir'),(12,2,5,4,'fir'),(18,8,4,4,'forest-basalt-outcrop'),(25,2,6,4,'fir'),(24,17,7,5,'fir'),(10,18,6,4,'fir')]
rects=[(1,10,9,5),(8,7,7,8),(14,13,12,4),(22,7,5,10),(26,9,6,4)]
walk,tiles=base(w,h,rects,ob,'trail')
points=[p('alder-trail-a',8,10,'ORIGINAL SURVEY STAKE','forest-survey-stake'),p('alder-trail-b',14,14,'DISPLACED BOUNDARY TRACE','alder-foundation'),p('alder-trail-test',23,12,'INDEPENDENT BOUNDARY TEST','astral-relation-console-painterly')]
doors=[dict(x=1,y=12,to='alder_town',tx=29,ty=11,label='ORCHARD LANE',created_with='locus-alder'),dict(x=31,y=10,to='alder_habitat',tx=2,ty=12,label='OLD ORCHARD / HABITAT',created_with='locus-alder',gate='alder_trail_commit')]
maps['alder_trail']=dict(name='Alder Basin / Survey Trail',theme='forest',objective='Find a consistent physical boundary through the woodland trail.',width=w,height=h,tiles=tiles,walk=walk,obstacles=obs(ob),points=points,doors=doors)
profiles['alder_trail']=profile('ALDER BASIN / SURVEY TRAIL','#c7bba0')
for k in ['alder_square','alder_trail']:
 m=maps[k];w,h=m['width'],m['height'];seen={(m['doors'][0]['x'],m['doors'][0]['y'])};q=deque(seen)
 while q:
  x,y=q.popleft()
  for xx,yy in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
   if 0<=xx<w and 0<=yy<h and m['walk'][yy*w+xx] and (xx,yy) not in seen:seen.add((xx,yy));q.append((xx,yy))
 for p0 in m['points']+m['doors']:assert (p0['x'],p0['y']) in seen,(k,p0['id'] if 'id' in p0 else p0['to'])
# Existing town and habitat release coordinates and native object identities are conserved.
town=maps['alder_town'];towndoor=next(d for d in town['doors'] if d['to'] in ['alder_habitat','alder_trail'])
towndoor.update(to='alder_trail',tx=2,ty=12,label='SURVEY TRAIL',created_with='locus-alder')
if not any(d['to']=='alder_square' for d in town['doors']):town['doors'].append(dict(x=1,y=10,to='alder_square',tx=35,ty=11,label='VILLAGE CENTER',created_with='locus-alder'))
town['walk'][10*town['width']+1]=True
hab=maps['alder_habitat'];door=next(d for d in hab['doors'] if d['x']==1 and d['y']==12)
door.update(to='alder_trail',tx=30,ty=10,label='SURVEY TRAIL',created_with='locus-alder')
if not any(d['to']=='alder_town' for d in hab['doors']):hab['doors'].append(dict(x=1,y=13,to='alder_town',tx=29,ty=11,label='EMERGENCY RETURN / LANE',created_with='locus-alder'))
hab['walk'][13*hab['width']+1]=True
for key,mid,txt in [
 ('alder_square_report','alder_square','The same verified municipal address now has two physical locations, and both dispatch orders bear the same signature. No household names copied.'),
 ('alder_square_commit','alder_square','Theo confirms the duplicate address is a regional incident, not clerical error. Follow the actual resident’s request.'),
 ('alder_trail_a','alder_trail','The original survey stake is unchanged at the independently measured orchard boundary.'),
 ('alder_trail_b','alder_trail','A second physical edge points toward the abandoned address, despite the original stake remaining fixed.'),
 ('alder_trail_commit','alder_trail','The independently measured marker establishes the stable original route. The displaced boundary is recorded separately.')
 ]:ref['environmentStories'][key]=dict(id=key,title=key.replace('_',' ').title(),text=txt,map=mid)
(D/'reference.json').write_text(json.dumps(ref,indent=2,ensure_ascii=False)+'\n');(D/'world-art-direction.json').write_text(json.dumps(profiles,indent=2,ensure_ascii=False)+'\n')
print('2 actual new Alder region maps, accessible anchors verified')
