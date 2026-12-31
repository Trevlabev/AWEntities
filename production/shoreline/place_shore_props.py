"""Deterministic, collision-safe placement of original painterly shoreline parts.
Native positions are authored as visual-only feet anchored inside blocked water.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import json,hashlib,random,math
q=Path(__file__).resolve().parent;root=q.parent.parent
m=json.load(open(root/'data/reference.json'))['maps'];manifest=json.load(open(q/'manifest.json'))
props={p.stem:Image.open(p).convert('RGBA') for p in (q/'props').glob('*.png')}
def dist(a,b):return math.hypot(a[0]-b[0],a[1]-b[1])
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
rows={};previews=[]
for i,md in enumerate(manifest['records']):
 id=md['map'];d=m[id];w,h=d['width'],d['height'];rng=random.Random(1302026+i);cells=d['tiles']
 candidates=[]
 for y in range(h):
  for x in range(w):
   if 'water' not in cells[y*w+x] or d['walk'][y*w+x]:continue
   for dx,dy in [(1,0),(-1,0),(0,1),(0,-1)]:
    nx=x+dx;ny=y+dy
    if not(0<=nx<w and 0<=ny<h):continue
    land=cells[ny*w+nx]
    if 'water' in land or 'wood' in land:continue
    # Anchor 4 units inside the water cell, avoiding nearby bridge timber,
    # doors, investigation points and existing obstacle footprints.
    fx=x*24+12+dx*8;fy=y*24+12+dy*8
    if any(dist((fx,fy),(float(p['x'])*24+12,float(p['y'])*24+12))<45 for p in d['points']+d['doors']):continue
    if any(o['x']*24-8<fx<(o['x']+o['w'])*24+8 and o['y']*24-8<fy<(o['y']+o['h'])*24+8 for o in d['obstacles']):continue
    if any('wood' in cells[qy*w+qx] for qy in range(max(0,y-1),min(h,y+2)) for qx in range(max(0,x-1),min(w,x+2))):continue
    jitter=rng.randint(-6,6);fx+=jitter*abs(dy);fy+=jitter*abs(dx)
    candidates.append((x,y,fx,fy,land))
 rng.shuffle(candidates);placed=[]
 limit={'road':15,'listening_gorge':6,'alder_habitat':10,'broadcast_ridge':14,'switchback_village':11,'relay_gorge':16}[id]
 for x,y,fx,fy,land in candidates:
  if len(placed)>=limit:break
  if any(dist((fx,fy),p['foot'])<33 for p in placed):continue
  # More low turf in narrow stream, isolated taller cattails in ponds.
  choices=['shore-sedge','shore-litter','shore-slate','shore-cattails'] if id!='listening_gorge' else ['shore-sedge','shore-litter','shore-cattails']
  key=choices[len(placed)%len(choices)]
  width=round(rng.uniform(19,31) if key!='shore-cattails' else rng.uniform(18,24),1)
  max_height=28 if key=='shore-cattails' else 23
  cell=[int(fx//24),int(fy//24)];assert cells[cell[1]*w+cell[0]].startswith('tile-water') and not d['walk'][cell[1]*w+cell[0]]
  placed.append({'asset':key,'cell':cell,'foot':[fx,fy],'width':width,'max_height':max_height,'flip_h':bool(rng.getrandbits(1))})
 rows[id]={'floor_overlay':md['overlay'],'walk_mask_sha256':md['mask_sha256'],'placements':placed}
 base=Image.open(root/'assets/world/dressing'/md['source']).convert('RGBA')
 final=Image.alpha_composite(base,Image.open(q/'runtime'/md['overlay']).convert('RGBA'))
 for p in sorted(placed,key=lambda p:p['foot'][1]):
  prop=props[p['asset']].copy();prop.thumbnail((round(p['width']*2),round(p['max_height']*2)),Image.Resampling.LANCZOS)
  if p['flip_h']:prop=prop.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
  final.alpha_composite(prop,(round(p['foot'][0]*2-prop.width/2),round(p['foot'][1]*2-prop.height)))
 # For a meaningful crop, choose actual area with the greatest number of new details.
 if placed:
  a=max(placed,key=lambda p:sum(dist(p['foot'],t['foot'])<135 for t in placed))
  fw,fh=base.size;xx,yy=a['foot'][0]*2,a['foot'][1]*2
  l=int(max(0,min(fw-540,xx-270)));t=int(max(0,min(fh-360,yy-180)))
  previews.append((id,base.crop((l,t,l+540,t+360)),final.crop((l,t,l+540,t+360))))
 print(id,len(placed))
p=q/'shoreline-art.json';p.write_text(json.dumps({'schema':1,'maps':rows,'authority':'presentation-only on original blocked water; native geometry unchanged'},indent=2)+'\n')
sheet=Image.new('RGB',(1080,388*len(previews)),'#1d2524');dd=ImageDraw.Draw(sheet)
for i,(id,b,a) in enumerate(previews):
 off=i*388;dd.text((8,off+5),id+' BEFORE',fill='#ecede6');dd.text((549,off+5),'AFTER / actual original terrain and new shoreline sprites',fill='#ecede6');sheet.paste(b.convert('RGB'),(0,off+25));sheet.paste(a.convert('RGB'),(540,off+25))
sheet.save(q/'shoreline-composition-review.jpg',quality=93)
print('Total',sum(len(r['placements']) for r in rows.values()))
