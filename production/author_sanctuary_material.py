"""First-party Room XIII floor. Three ordinary floors overlap at the shelter's
authored partitions; the resolved version retains all three histories, not a
uniform recolor. Original procedural editable material source, no external inputs."""
from pathlib import Path
import hashlib,json
import numpy as np
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[1]
W,H=480,288
rng=np.random.default_rng(130013)
yy,xx=np.mgrid[:H,:W]
noise=rng.normal(0,1.5,(H,W))
def color(base,delta):
 return np.clip(np.array(base,dtype=float)+delta[...,None],0,255).astype('uint8')
# Inez's writing-room boards, Cal's hard utility tiles, Noor's woven floor.
wood=np.zeros((H,W))
for y in range(0,H,13):
 x=-int(rng.integers(0,140))
 while x<W:
  le=int(rng.integers(85,155))
  wood[y:min(y+13,H),max(0,x):min(W,x+le)]+=int(rng.integers(-6,8))
  if 0<x<W:wood[y:min(y+13,H),x]-=18
  x+=le
wood+=2.1*np.sin(xx*.17+yy*1.1)+.8*np.cos(xx*.47+yy*.41)+noise
wood[yy%13==12]-=16;wood[yy%13==0]+=7
tile=(((xx//24+yy//24)%2)*5.0-2.5)+noise
tile[(xx%24==0)|(yy%24==0)]-=13
tile[(xx%24==1)|(yy%24==1)]+=5
weave=1.5*((xx+yy)%2)+1.4*(xx%3==0)+2.5*np.cos(yy*.15)+noise
# A central shared area remains visually quiet beneath the actual separate rug.
wood_img=color((104,81,61),wood)
tile_img=color((76,83,81),tile)
weave_img=color((103,89,72),weave)
manifest=[]
for settled in [False,True]:
 a=wood_img.copy()
 boundary1=194+(0 if settled else (np.sin((yy[:,0]-10)*.085)*2).astype(int));boundary2=313+(0 if settled else (np.cos((yy[:,0]+10)*.09)*3).astype(int))
 if settled:boundary1=np.full(H,194);boundary2=np.full(H,313)
 mask1=xx>=np.asarray(boundary1).reshape(H,1);mask2=xx>=np.asarray(boundary2).reshape(H,1)
 a[mask1]=tile_img[mask1];a[mask2]=weave_img[mask2]
 # Age and worn footpaths, not blurry random dirt.
 light=5*np.exp(-((xx-252)**2/170**2+(yy-150)**2/110**2))-5*(np.abs(xx-240)/240)**2-6*(np.abs(yy-150)/150)**2
 if settled: light+=2*np.exp(-((xx-252)**2/110**2+(yy-143)**2/75**2))
 a=np.clip(a.astype(float)+light[...,None],0,255).astype('uint8')
 im=Image.fromarray(a,'RGB');d=ImageDraw.Draw(im)
 # Transition joints sit exactly at existing partitions, never suggest collision.
 for loc in [boundary1,boundary2]:
  if settled:
   x=int(loc[0]);d.line((x-2,49,x-2,264),fill='#4c4034',width=1);d.line((x-1,49,x+1,264),fill='#877052',width=2);d.line((x+2,49,x+2,264),fill='#aa8d65',width=1)
  else:
   pts=[(int(loc[y]),y) for y in range(49,265)];d.line(pts,fill='#43392e',width=3)
   d.line([(x+2,y) for x,y in pts],fill='#997e70',width=1)
   # Tiny joint interruptions imply the room has joined three places.
   for y in (77,123,185,227):d.line((int(loc[y])-5,y,int(loc[y])+4,y+3),fill='#57443c',width=1)
 # Actual architectural skirting and rug threshold strips.
 d.rectangle((0,0,W-1,47),fill='#42392e');d.rectangle((23,46,456,48),fill='#544539')
 d.line((24,50,24,263,456,263,456,50),fill='#4e4337',width=2)
 # Right-hand woven runner features a restrained edge band. It does not
 # replace the shared table's existing rug geometry.
 for x in (319,322,449,452):
  d.line((x,54,x,258),fill='#74624e' if x in (319,452) else '#b19b75',width=1)
 p=ROOT/'assets/world/dressing'/('floor-sanctuary-settled.webp' if settled else 'floor-sanctuary-tension.webp')
 im.resize((960,576),Image.Resampling.NEAREST).save(p,'WEBP',lossless=True,quality=100,method=6)
 manifest.append({'asset':str(p.relative_to(ROOT)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'production/author_sanctuary_material.py','description':'Three joined floors; settled seams persist as deliberate physical trim.' if settled else 'Three joined floors; misaligned seams during case escalation.','rights':'Original first-party GreenKappa Labs candidate; deterministic procedural texture.'})
for name in ['aftercare-empty-sleeve.svg','aftercare-cassette-case.svg','aftercare-folded-note.svg']:
 p=ROOT/'assets/world/dressing'/name;manifest.append({'asset':str(p.relative_to(ROOT)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'Editable original SVG master','rights':'First-party GreenKappa Labs candidate; no external assets.'})
(ROOT/'data/sanctuary-aftercare-art-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
