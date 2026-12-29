"""Derive runtime atlases from the exact founder-supplied Affinities.zip."""
from pathlib import Path
from zipfile import ZipFile
from PIL import Image
from io import BytesIO
import hashlib,json,sys
source=Path(sys.argv[1]);root=Path(__file__).resolve().parents[2]
dest=root/'assets/encounter/kinesis-affinities';dest.mkdir(parents=True,exist_ok=True);out=[]
with ZipFile(source) as z:
 for item in z.namelist():
  original=z.read(item);im=Image.open(BytesIO(original)).convert('RGBA')
  assert im.size==(1920,1536)
  atlas=Image.new('RGBA',(960,768))
  for i in range(20):
   x=(i%5)*384;y=(i//5)*384
   cell=im.crop((x,y,x+384,y+384)).resize((192,192),Image.Resampling.LANCZOS)
   atlas.alpha_composite(cell,((i%5)*192,(i//5)*192))
  name=Path(item).stem.lower()+'.webp';p=dest/name
  atlas.save(p,format='WEBP',lossless=False,quality=90,method=6,exact=True)
  check=Image.open(p);assert check.mode=='RGBA' and check.size==(960,768) and check.getextrema()[-1][0]==0
  out.append({'affinity':Path(item).stem,'path':str(p.relative_to(root)),'sourceSha256':hashlib.sha256(original).hexdigest(),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'frames':20,'grid':[5,4],'cell':[192,192]})
(root/'data/kinesis-affinity-motion.json').write_text(json.dumps({'source':'Founder-supplied KINESIS II Affinities.zip (Drive 1pwaCFJueSPqHhl7-3VL0G9Hn4YHmxdcO); original 15 384px cell atlases, optimized runtime 192px preserves alpha and frame order.','sourceSHA256':hashlib.sha256(source.read_bytes()).hexdigest(),'entries':out},indent=2))
