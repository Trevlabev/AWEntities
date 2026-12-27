from PIL import Image
from pathlib import Path
import sys,hashlib,json
source=Path(sys.argv[1]);out=Path(__file__).resolve().parents[2]/'assets/cinematic/elevator'
im=Image.open(source).convert('RGB');im=im.resize((960,576),Image.Resampling.LANCZOS)
im.save(out/'cab.webp',quality=91)
# Exact section of original master: door panels cut at 960px scene coordinates.
for name,box in (('left',(237,120,479,496)),('right',(479,120,722,496))):
 im.crop(box).save(out/(name+'.webp'),quality=92)
assets={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in out.glob('*.webp')}
(out/'provenance.json').write_text(json.dumps({'sourceSHA256':hashlib.sha256(source.read_bytes()).hexdigest(),'source':'First-party original generated elevator master, retained privately; exact crop and resize.','assets':assets},indent=2)+'\n')
print(assets)
