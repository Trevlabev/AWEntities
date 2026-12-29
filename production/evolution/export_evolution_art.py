from PIL import Image,ImageDraw
from pathlib import Path
import numpy as np,hashlib,json,sys
R=Path(__file__).resolve().parents[2]
P=Path(sys.argv[1]);src=Image.open(P/'evolution-transparent-atlas.png').convert('RGBA')
dest=R/'assets/sprites';w,h=src.size
sheet=Image.new('RGB',(1400,760),'#17232d');draw=ImageDraw.Draw(sheet)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
manifest=[]
for i,(id,name) in enumerate([('017','Flickerwing'),('018','Luminarch'),('086','Lucerna'),('094','Vantamaw')]):
 rows=[]
 for j,pose in enumerate(['front','back']):
  cell=src.crop((round(i*w/4),round(j*h/2),round((i+1)*w/4),round((j+1)*h/2)))
  a=np.array(cell);a[:,:,3][a[:,:,3]<=8]=0;a[a[:,:,3]==0,:3]=0
  cell=Image.fromarray(a);bbox=cell.getchannel('A').getbbox()
  assert bbox and bbox[0]>1 and bbox[1]>1 and bbox[2]<cell.width-1 and bbox[3]<cell.height-1,(name,pose,bbox)
  art=cell.crop(bbox);art.thumbnail((476,476),Image.Resampling.LANCZOS)
  runtime=Image.new('RGBA',(512,512));runtime.alpha_composite(art,((512-art.width)//2,490-art.height))
  path=dest/f'AWE-{id}-{pose}.png';runtime.save(path,optimize=True)
  rows.append({'path':str(path.relative_to(R)),'sha256':sha(path)})
  art.thumbnail((330,330),Image.Resampling.LANCZOS);sheet.paste(art,(i*350+(350-art.width)//2,j*380+15),art)
  draw.text((i*350+12,j*380+352),f'AWE-{id}  {name}  /  {pose}',fill='#e7e9e3')
  if pose=='front':
   icon=runtime.resize((64,64),Image.Resampling.LANCZOS);path=dest/f'AWE-{id}-icon.png';icon.save(path,optimize=True)
   rows.append({'path':str(path.relative_to(R)),'sha256':sha(path)})
 manifest.append({'entity':f'AWE-{id}','name':name,'runtime':rows,'qualification':'512px front/back paired transparent source crops with original anatomy, 64px icon'})
sheet.save(P/'evolution-contact-sheet.jpg',quality=93)
(R/'data/evolution-art-manifest.json').write_text(json.dumps({'source':'GreenKappa Labs original artwork generated using only first-party Flickit, Lanternit and Vantling reference. Both original masters private; final transparent derivative retained.','design_source_sha256':sha(P/'evolution-concept-atlas.png'),'transparent_source_sha256':sha(P/'evolution-transparent-atlas.png'),'asset_ids':manifest},indent=2)+'\n')
