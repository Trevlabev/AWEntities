"""Extract original first-party generated props to normalized alpha-bearing sprites."""
from pathlib import Path
from PIL import Image
import hashlib,json
import numpy as np
ROOT=Path(__file__).resolve().parents[1]
src=ROOT/'production/source-masters/quality08/forest-props.png'
im=Image.open(src).convert('RGB')
assert im.size==(1448,1086),im.size
names=['moss-boulder','fern-patch','berry-shrub','fallen-cedar','survey-stake','cable-reel','road-reflector','fungal-stump','hemlock','cedar','dead-snag','basalt-outcrop']
rows=[0,306,645,1086];cols=[0,365,725,1087,1448]
out=ROOT/'assets/world/dressing'; records=[]
for j,name in enumerate(names):
 r,c=divmod(j,4);arr=np.asarray(im.crop((cols[c],rows[r],cols[c+1],rows[r+1])),dtype=np.float32)
 # Remove saturated magenta, including antialiased key spill. Green channel protects dark natural shadows.
 red,green,blue=np.moveaxis(arr,-1,0)
 excess=np.minimum(red,blue)-green
 alpha=1-np.clip((excess-24)/90,0,1)
 alpha[(red>180)&(blue>180)&(green<90)]=0
 alpha[alpha<.08]=0;alpha[alpha>.97]=1
 spill=(excess>24)&(alpha>0)&(alpha<1)
 arr[:,:,0][spill]=np.minimum(red[spill],green[spill]+24)
 arr[:,:,2][spill]=np.minimum(blue[spill],green[spill]+24)
 outarr=np.dstack((arr,alpha*255)).astype(np.uint8)
 sprite=Image.fromarray(outarr,'RGBA');bbox=sprite.getbbox();assert bbox and bbox[2]-bbox[0]>55
 sprite=sprite.crop(bbox);sprite.thumbnail((240,280),Image.Resampling.LANCZOS)
 canvas=Image.new('RGBA',(sprite.width+4,sprite.height+4));canvas.alpha_composite(sprite,(2,2))
 p=out/f'forest-{name}.png';canvas.save(p,optimize=True)
 records.append({'asset':p.relative_to(ROOT).as_posix(),'size':canvas.size,'bounds':canvas.getbbox(),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'first-party generated forest prop sheet 0.8'})
(ROOT/'data/forest-props-manifest.json').write_text(json.dumps({'sourceSha256':hashlib.sha256(src.read_bytes()).hexdigest(),'provenance':'GreenKappa Labs original AI-assisted production; not extracted game art','assets':records},indent=2)+'\n')
