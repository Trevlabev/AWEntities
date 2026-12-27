from PIL import Image
from pathlib import Path
import sys,json,hashlib
street,traffic=map(Path,sys.argv[1:3]);out=Path(__file__).resolve().parents[2]/'assets/cinematic'
Image.open(street).convert('RGB').resize((1440,864),Image.Resampling.LANCZOS).save(out/'street.webp',quality=90)
atlas=Image.open(traffic).convert('RGBA')
for i,name in enumerate(('traffic-east','traffic-west')):
 cell=atlas.crop((i*atlas.width//2,0,(i+1)*atlas.width//2,atlas.height))
 cell=cell.crop(cell.getchannel('A').getbbox());cell.thumbnail((512,240),Image.Resampling.LANCZOS);cell.save(out/(name+'.png'))
assets=['street.webp','traffic-east.png','traffic-west.png']
(out/'opening-motion-provenance.json').write_text(json.dumps({'firstParty':True,'source':'Original generated street and two vehicle masters; preserved privately.','masterSHA256':{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in (street,traffic)},'runtime':{p:hashlib.sha256((out/p).read_bytes()).hexdigest() for p in assets}},indent=2)+'\n')
