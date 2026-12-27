"""Original proposed Patterned evolution family; original mechanics and ID mapping retained."""
from pathlib import Path
from PIL import Image
import hashlib,json
import numpy as np
ROOT=Path(__file__).resolve().parents[1]
source=ROOT/'production/source-masters/quality08/patterned-family.png'
im=Image.open(source).convert('RGB');assert im.size==(1536,1024)
cols=[0,450,925,1536];rows=[0,512,1024]
assets=[]
for c,entity in enumerate(['AWE-004','AWE-005','AWE-006']):
 for r,angle in enumerate(['front','back']):
  rgb=np.array(im.crop((cols[c],rows[r],cols[c+1],rows[r+1])),dtype=np.float32)
  red,green,blue=np.moveaxis(rgb,-1,0)
  spill=np.minimum(red,blue)-green
  a=1-np.clip((spill-28)/92,0,1)
  a[(red>175)&(blue>175)&(green<95)]=0
  a[a<.07]=0;a[a>.98]=1
  fringe=(spill>28)&(a>0)&(a<1)
  rgb[:,:,0][fringe]=np.minimum(red[fringe],green[fringe]+22)
  rgb[:,:,2][fringe]=np.minimum(blue[fringe],green[fringe]+22)
  crop=Image.fromarray(np.dstack([rgb,a*255]).astype(np.uint8),'RGBA'); used=crop.getbbox()
  assert used and used[0]>0 and used[1]>0 and used[2]<crop.width and used[3]<crop.height,(entity,angle,used,crop.size)
  crop=crop.crop(used)
  maxside=[187,219,237][c];crop.thumbnail((maxside,maxside),Image.Resampling.LANCZOS)
  canvas=Image.new('RGBA',(256,256));canvas.alpha_composite(crop,((256-crop.width)//2,246-crop.height))
  p=ROOT/f'assets/sprites/{entity}-{angle}.png';canvas.save(p,optimize=True)
  assets.append({'entity':entity,'angle':angle,'asset':str(p.relative_to(ROOT)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bounds':canvas.getbbox()})
  if angle=='front':
   p=ROOT/f'assets/sprites/{entity}-icon.png';canvas.resize((64,64),Image.Resampling.LANCZOS).save(p,optimize=True);assets.append({'entity':entity,'angle':'icon','asset':str(p.relative_to(ROOT)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
(ROOT/'data/patterned-family-art-manifest.json').write_text(json.dumps({'sourceSha256':hashlib.sha256(source.read_bytes()).hexdigest(),'provenance':'GreenKappa Labs first-party AI-assisted; original proposed family development; founder final art acceptance pending','existingEntityIdsRetained':True,'assets':assets},indent=2)+'\n')
