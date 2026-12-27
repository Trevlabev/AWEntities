from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,json,hashlib
R=Path(__file__).resolve().parents[1]; src=R/'production/world-masters/twelve-pines-witness-master.png';a=Image.open(src).convert('RGBA');out=[]
def crop(box):
 im=a.crop(box);arr=np.array(im);arr[:,:,3][arr[:,:,3]<6]=0;return Image.fromarray(arr)
def record(path,role,kind):out.append({'path':str(path.relative_to(R)),'role':role,'kind':kind,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
for role,portrait,body in [('inez',(53,30,580,617),(226,672,431,1210)),('cal',(641,6,1237,617),(815,654,1040,1209))]:
 p=crop(portrait);p.thumbnail((440,440),Image.Resampling.LANCZOS);b=Image.new('RGBA',(440,440),(24,35,41,255));b.alpha_composite(p,((440-p.width)//2,440-p.height));path=R/'assets/cinematic/portraits'/f'{role}.webp';b.convert('RGB').save(path,'WEBP',quality=95);record(path,role,'portrait')
 sprite=crop(body);sprite.thumbnail((55,104),Image.Resampling.LANCZOS);base=Image.new('RGBA',(64,108));base.alpha_composite(sprite,((64-sprite.width)//2,106-sprite.height));path=R/'assets/sprites'/f'map-{role}.png';base.save(path,optimize=True);record(path,role,'field sprite')
 # Derived speaker frames use small local expression changes and breathing from the actual character artwork.
 # These are not invented full-body action poses. Editable source atlas remains unchanged.
 for pose in ['idle','talk','concern','step']:
  frame=base.copy()
  if pose=='talk':
   # Rotate the visible mouth region by one pixel to articulate only the lower face.
   y=34 if role=='inez' else 35;region=frame.crop((28,y,38,y+6));frame.paste(region,(28,y+1),region)
  elif pose=='concern':
   y=30 if role=='inez' else 31;region=frame.crop((25,y,39,y+4));frame.paste(region,(25,y+1),region)
  elif pose=='step':
   # Lift one boot only; stable anchor, not whole-sprite bobbing.
   boot=frame.crop((25,93,32,106));frame.paste(boot,(25,92),boot)
  path=R/'assets/sprites/actors'/f'{role}-{pose}.png';frame.save(path,optimize=True);record(path,role,'derived expression '+pose)
(R/'data/twelve-pines-witness-art-manifest.json').write_text(json.dumps({'sourceSha256':hashlib.sha256(src.read_bytes()).hexdigest(),'provenance':'Original AI-assisted GreenKappa Labs character artwork; first-party style references only. Derived local expression frames, no third-party game assets.', 'assets':out},indent=2)+'\n')
