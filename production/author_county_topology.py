"""Explicit editorial route reconstruction; one canonical source for collision, art, exits.
Reapply from the preserved topology-1 reference only (no repeated mutation).
"""
from pathlib import Path
import json,random,collections,hashlib
import numpy as np
from PIL import Image,ImageDraw,ImageFilter,ImageFont
from scipy.ndimage import gaussian_filter,map_coordinates,distance_transform_edt
root=Path(__file__).resolve().parents[1]; path=root/'data/reference.json'; d=json.loads(path.read_text()); maps=d['maps']
assert not maps['road'].get('countyLayout'), 'already applied'
def door(mapid,to,x,y):
 p=next(p for p in maps[mapid]['doors'] if p['to']==to);p.update(x=x,y=y)
def arrive(mapid,to,x,y):
 p=next(p for p in maps[mapid]['doors'] if p['to']==to);p.update(tx=x,ty=y)
door('road','motel',22,4);arrive('motel','road',22,5)
door('clearing','road',10,18);arrive('road','clearing',10,17)
door('clearing','relay',21,12);arrive('relay','clearing',21,13)
# Curated woodland corridors, not rectangular arena. Protect existing procedural
# cells, all authored points and approach sockets; closed cells receive visible art.
clusters={
 'road':[(1,2,1,2),(4,2,4,1),(6,3,2,1),(11,2,4,1),(17,2,3,1),(17,3,2,2),(25,2,4,1),(27,3,2,2),(1,9,2,3),(9,10,2,2),(15,11,3,1),(18,10,2,2),(21,10,3,2),(27,10,2,2),(28,12,1,1),(1,17,2,3),(4,18,5,2),(9,19,2,1),(15,17,2,2),(19,17,3,1),(27,17,2,2),(11,20,3,1),(25,19,2,1)],
 'clearing':[(1,2,5,1),(5,3,3,1),(11,2,3,1),(14,3,2,1),(25,2,2,2),(25,5,2,1),(1,5,2,3),(5,7,3,1),(9,6,2,2),(16,5,1,1),(20,5,3,1),(23,6,2,1),(25,8,2,2),(9,11,3,2),(1,11,2,4),(10,13,3,1),(13,15,2,1),(16,15,3,1),(18,10,2,2),(23,10,2,2),(25,12,2,2),(25,16,2,1),(20,17,4,2),(11,17,2,2),(8,15,2,2)]
}
# Routes deliberately shaped to allow an alternate loop and meaningful cul-de-sac.
paths={
 'road':[
 ([(1,6),(5,6),(9,6),(13,6),(17,6),(19,6),(22,6),(22,4)],2.0,'road'),
 ([(18,6),(23,6),(27,6),(28,7),(30,8)],1.4,'drive'),
 ([(9,6),(10,5),(10,3),(10,2)],1.25,'trail'),
 ([(14,6),(14,8),(15,9),(13,10),(12,12),(12,16),(13,17),(17,18),(23,18),(24,18)],1.1,'trail'),
 ([(27,7),(26,8),(26,10),(25,12)],1.05,'trail')],
 'clearing':[
 ([(10,18),(10,16),(11,15),(12,14),(13,12),(12,10),(10,9),(8,9),(8,6),(6,5),(5,5)],1.25,'trail'),
 ([(12,10),(12,8),(12,6),(14,5),(17,6),(18,7),(19,7),(19,11),(19,13),(21,13),(21,12)],1.15,'trail'),
 ([(13,12),(13,14),(15,14),(19,14),(21,15),(24,15)],1.15,'trail'),
 ([(21,13),(24,13),(24,15)],1.1,'trail')]
}
protected={'road':[(2,6),(3,7),(7,8),(9,4),(10,6),(15,9),(16,10),(17,10),(17,6),(25,12),(25,16),(26,6),(27,7),(28,7),(29,8),(22,5),(10,3),(6,6)],
'clearing':[(10,9),(10,10),(10,17),(21,13),(17,6),(18,6)]}
def neighbors(q):
 x,y=q;return [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]
def cells(m):return {(x,y) for y in range(m['height']) for x in range(m['width']) if m['walk'][y*m['width']+x]}
def flood(walk,points,start):
 seen={start};q=collections.deque([start])
 while q:
  for n in neighbors(q.popleft()):
   if n not in seen and n in walk and n not in points:seen.add(n);q.append(n)
 return seen
def valid(walk,pts,doors,start):
 stop=pts|doors;seen=flood(walk,stop,start)
 return seen==walk-stop and all(any(n in seen for n in neighbors(p)) for p in stop)
for id in ['road','clearing']:
 m=maps[id];original=cells(m);w,h=m['width'],m['height'];pts={(p['x'],p['y']) for p in m['points']};doors={(p['x'],p['y']) for p in m['doors']}
 walk=original.copy();assert (pts|doors)<=walk
 start=(2,6) if id=='road' else (10,17)
 # Every existing authored obstacle retained. Cut only intentionally selected paths.
 fixed=set(protected[id])|pts|doors
 for p in pts|doors:fixed.update(n for n in neighbors(p) if n in original)
 # Keep full procedural bridge and correct travel corridors.
 for x,y in [(11,13),(12,13),(13,13),(11,14),(12,14),(13,14),(11,15),(12,15),(13,15),(25,13),(25,14),(25,15)]:fixed.add((x,y))
 assert valid(walk,pts,doors,start), (id,'baseline connectivity')
 added=[]
 for x,y,ww,hh in clusters[id]:
  for yy in range(y,y+hh):
   row=[]
   for xx in range(x,x+ww):
    q=(xx,yy)
    if q not in walk or q in fixed:continue
    trywalk=walk-{q}
    if valid(trywalk,pts,doors,start):
     walk=trywalk;row.append(xx);added.append(q)
   # group adjacent closed cells so trunks map to actual footprint
   for _,group in __import__('itertools').groupby(enumerate(row),lambda t:t[1]-t[0]):
    coords=[xx for _,xx in group]
    if coords:m['obstacles'].append({'x':coords[0],'y':yy,'w':len(coords),'h':1,'asset':'fir','county_authored':True})
 m['walk']=[(x,y) in walk for y in range(h) for x in range(w)]
 for x,y in added:m['tiles'][y*w+x]=f'tile-pine-{(x+y)%4}'
 m['countyLayout']={'version':1,'formerWalkable':[list(q) for q in sorted(added)],'entrances':{p['to']:[p['x'],p['y']] for p in m['doors']},'paths':[{'points':seq,'width':ww,'kind':kind} for seq,ww,kind in paths[id]]}
 print(id,'closed',len(added),'walkable',len(walk),'connected',valid(walk,pts,doors,start))
 assert len(added)>=30 and valid(walk,pts,doors,start)
path.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n')
profile=root/'data/world-art-direction.json';pr=json.loads(profile.read_text());pr['road']['lights']=[[6,5],[22,4],[27,6]];pr['clearing']['lights']=[[5,5],[21,12],[24,15]]
profile.write_text(json.dumps(pr,indent=2,ensure_ascii=False)+'\n')
