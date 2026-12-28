"""Original deterministic 2D material for the actual Lost Property tile grid."""
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parents[1]
W,H=19*48,14*48
rng=np.random.default_rng(1137)
yy,xx=np.mgrid[:H,:W]
falloff=np.clip(1-((xx-W*.50)/(W*.70))**2-((yy-H*.5)/(H*.95))**2,0,1)
base=np.zeros((H,W,3),dtype=np.float32)
# Quarry tile, dirty warm highlights, fixed orthogonal room geometry.
for y in range(0,H,48):
 for x in range(0,W,48):
  tone=rng.uniform(-7,7)
  base[y:y+48,x:x+48]=np.array([42,43,40])+tone
base += falloff[:,:,None]*np.array([26.,22.,15.])
base += rng.normal(0,1.9,(H,W,1))
for y in range(0,H,48):
 base[y:y+1,:,:]*=.55
 base[y+1:y+2,:,:]+=4
for x in range(0,W,48):
 base[:,x:x+1,:]*=.55
 base[:,x+1:x+2,:]+=3
shade=np.clip((yy-H*.13)/180,0,1);base*=((.65+shade*.35)[:,:,None])
im=Image.fromarray(np.uint8(np.clip(base,0,255)),'RGB');d=ImageDraw.Draw(im)
# faded ochre aisle markings channel foot traffic toward the desk and exit.
for x in [7*48+12,12*48-12]:
 for y in range(6*48,11*48,28):
  d.line([(x,y),(x,y+17)],fill=(103,88,60),width=2)
# room boundary recess and entrance mat
d.rectangle((2*48,3*48,17*48-1,12*48-1),outline=(77,72,59),width=3)
d.rectangle((8*48+8,11*48-6,11*48-8,12*48-4),fill=(41,42,37),outline=(91,83,61),width=2)
im.save(root/'assets/world/dressing/floor-dark-lost-property.webp',quality=94,method=6)
