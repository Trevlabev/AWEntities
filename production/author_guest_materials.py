"""Original deterministic runtime floor plates, no external image inputs.
Plank dimensions are authored at the existing 480x288 logical room scale."""
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
import hashlib,json
root=Path(__file__).resolve().parents[1];dest=root/'assets/world/dressing'
W,H=480,288
def mix(base,delta):
 return tuple(max(0,min(255,round(b+d))) for b,d in zip(base,delta))
def plate(name,seed,base,kind,rug,accent):
 rng=np.random.default_rng(seed);a=np.zeros((H,W,3),dtype=np.float64)
 for y in range(H):
  for x in range(W):
   a[y,x]=base
 if kind=='wood':
  # Real-sized staggered boards with restrained grain, laid across a 20-cell room.
  for j,y in enumerate(range(0,H,10)):
   x=-((j*47)%124)
   while x<W:
    length=int(rng.integers(108,188));v=float(rng.integers(-7,8))
    a[y:min(y+10,H),max(0,x):min(W,x+length)]+=v
    yy=min(y+9,H-1);a[yy,max(0,x):min(W,x+length)]-=13
    if 0<=x<W:a[y:min(y+9,H),x]-=10
    x+=length
  a+=rng.normal(0,.8,(H,W,1))
  for y in range(H):
   a[y]+=np.sin(np.arange(W)*.085+y*.91)[:,None]*1.7
 else:
  for y in range(H):
   for x in range(W):
    a[y,x]+=((x+y)%2)*1.8+((x//24+y//24)%2)*2.5
    if kind=='tile' and (x%24==0 or y%24==0):a[y,x]-=10
  a+=rng.normal(0,1.5,(H,W,1))
 im=Image.fromarray(np.clip(a,0,255).astype('uint8'),'RGB')
 d=ImageDraw.Draw(im);x,y,x2,y2=rug
 d.rectangle((x-2,y-2,x2+2,y2+2),fill=mix(base,[-12]*3))
 d.rectangle(rug,fill=accent)
 c0=mix(accent,[16]*3);c1=mix(accent,[-12]*3)
 d.rectangle((x+3,y+3,x2-3,y2-3),outline=c0,width=1)
 d.rectangle((x+7,y+7,x2-7,y2-7),outline=c1,width=1)
 # Woven bands and individual small repeated ornament, not stretched imagery.
 for yy in range(y+10,y2-9,4):
  d.line((x+9,yy,x2-9,yy),fill=mix(accent,[2]*3),width=1)
 for xx in range(x+18,x2-12,24):
  for yy in range(y+17,y2-12,22):
   d.polygon([(xx,yy-3),(xx+4,yy),(xx,yy+3),(xx-4,yy)],fill=c0)
 # Architectural skirting and edge shading integrated in the floor plate.
 d.rectangle((0,0,W-1,47),fill=mix(base,[-20]*3))
 d.rectangle((0,47,W-1,49),fill=mix(base,[-37]*3))
 d.line((24,51,24,263,456,263,456,51),fill=mix(base,[-22]*3),width=3)
 im=im.resize((960,576),Image.Resampling.NEAREST)
 p=dest/f'floor-{name}.webp';im.save(p,'WEBP',lossless=True,quality=100,method=6)
 return {'asset':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'production/author_guest_materials.py','seed':seed,'rights':'original deterministic GreenKappa Labs candidate, no external inputs'}
manifest=[
plate('guest04',407,(102,78,55),'wood',(89,145,304,223),(112,70,58)),
plate('guest08',808,(80,83,82),'tile',(134,146,375,226),(62,78,85)),
plate('guest12',1212,(116,100,74),'carpet',(89,142,325,229),(79,103,86)),
plate('guest-hall',1300,(91,72,60),'carpet',(44,125,435,185),(101,67,58))]
(root/'data/guest-material-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('Authored 4 original room and corridor floor plates with true-sized weave/planks')
