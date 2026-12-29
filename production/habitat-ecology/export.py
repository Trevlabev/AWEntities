from PIL import Image, ImageDraw
from pathlib import Path
import numpy as np
import sys
root=Path(sys.argv[1]).resolve()
source=Image.open(root/'roaming-creatures-source.png').convert('RGBA')
dest=Path.cwd()/'assets/sprites'
sheet=Image.new('RGB',(1050,760),'#17232d')
draw=ImageDraw.Draw(sheet)
for i,(id,name) in enumerate([('016','Flickit'),('085','Lanternit'),('093','Vantling')]):
 for j,pose in enumerate(['front','back']):
  cell=source.crop((i*512,j*512,(i+1)*512,(j+1)*512))
  a=np.array(cell)
  a[:,:,3][a[:,:,3]<=3]=0
  # Remove invisible RGB only; retain fractional alpha along original silhouette.
  a[a[:,:,3]==0,:3]=0
  cell=Image.fromarray(a)
  bbox=cell.getchannel('A').getbbox()
  assert bbox and bbox[0]>1 and bbox[1]>1 and bbox[2]<511 and bbox[3]<511,(id,pose,bbox)
  art=cell.crop(bbox);art.thumbnail((476,476),Image.Resampling.LANCZOS)
  runtime=Image.new('RGBA',(512,512));runtime.alpha_composite(art,((512-art.width)//2,490-art.height))
  runtime.save(dest/f'AWE-{id}-{pose}.png',optimize=True)
  art.thumbnail((330,330),Image.Resampling.LANCZOS);sheet.paste(art,(i*350+(350-art.width)//2,j*380+15),art)
  draw.text((i*350+12,j*380+352),f'AWE-{id}  {name}  /  {pose}',fill='#e7e9e3')
  if pose=='front':
   icon=runtime.resize((64,64),Image.Resampling.LANCZOS);icon.save(dest/f'AWE-{id}-icon.png',optimize=True)
sheet.save(root/'asset-contact-sheet.jpg',quality=93)
