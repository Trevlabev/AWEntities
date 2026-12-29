"""Generate the one native map record and optimized first-party presentation assets.
No state mutations or existing world map replacements."""
import argparse,json,pathlib
from PIL import Image
from map_design import *
p=argparse.ArgumentParser();p.add_argument('project',type=pathlib.Path);p.add_argument('renders',type=pathlib.Path);arg=p.parse_args();proj=arg.project
root=proj/'assets/world/dressing'
floor=arg.renders/'floor-interstice.png'
im=Image.open(floor).convert('RGB');assert im.size==(WIDTH*48,HEIGHT*48)
im.save(root/'floor-interstice.webp',quality=88,method=6)
files=sorted(arg.renders.glob('ics-*.png'));assert len(files)==9
for f in files:
 im=Image.open(f).convert('RGBA');b=im.getbbox();assert b
 im=im.crop(b);im.thumbnail((384,384),Image.Resampling.LANCZOS)
 im.save(root/f.name,optimize=True)
pts=[{'id':id,'x':x,'y':y,'label':label,'kind':'terminal','asset':asset} for id,x,y,label,asset in POINTS]
m={'name':'THE INTERSTICE / RELATION NEXUS','theme':'hq','objective':'Explore the habitats, exchange partners, or return through the anchor.','width':WIDTH,'height':HEIGHT,'walk':[walk(x,y) for y in range(HEIGHT) for x in range(WIDTH)],'tiles':['tile-archive-1' if walk(x,y) else 'tile-archive-0' for y in range(HEIGHT) for x in range(WIDTH)],'doors':[],'points':pts,'obstacles':[]}
# Prove all six terminals can be reached from the arrival cell, ignoring decorative sprites.
from collections import deque
occupied={(q['x'],q['y']) for q in pts};start=(12,16);seen={start};q=deque([start])
while q:
 x,y=q.popleft()
 for xx,yy in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
  if (xx,yy) not in seen and (xx,yy) not in occupied and walk(xx,yy):seen.add((xx,yy));q.append((xx,yy))
assert all(any(abs(x-a)+abs(y-b)==1 for x,y in seen) for a,b in occupied)
p=proj/'data/reference.json';data=json.loads(p.read_text());data['maps']['interstice']=m;p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
dressing=[]
for x,y in [(9,3),(9,9),(19,3),(19,9),(9,13),(19,13)]:dressing.append(['ics-column',x,y,47])
for x,y in [(19,5),(19,15),(19,19)]:dressing.append(['ics-observation-screen',x,y,43])
for x,y in [(9,5),(1,5),(1,8)]:dressing.append(['ics-terrarium',x,y,43])
for asset,x,y,size in [('astral-folded-structure',9,15,47),('astral-suspended-stack',9,19,46)]:dressing.append([asset,x,y,size])
assert all(not walk(x,y) for _,x,y,_ in dressing)
p=proj/'data/world-art-direction.json';a=json.loads(p.read_text());a['interstice']={'label':'INTERSTICE','ink':'#b8cfc4','tint':'#83ada2','walls':[],'dressing':dressing,'zones':[],'lights':[[5,5],[23,5],[5,15],[23,15],[14,16]],'atmosphere':'motes','battle':'','floor':'interstice'};p.write_text(json.dumps(a,ensure_ascii=False,indent=2)+'\n')
print('map',WIDTH,HEIGHT,'reachable',len(seen),'valid walk cells',sum(m['walk']),'points',len(pts),'authored architectural dressings',len(dressing))
