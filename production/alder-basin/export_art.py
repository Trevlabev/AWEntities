from PIL import Image
from pathlib import Path
import hashlib,json
import sys
root=Path(__file__).resolve().parents[2];src=Path(sys.argv[1]);rows=[]
def export(master, dst, maxsize, crop=None):
 p=src/master;im=Image.open(p)
 if crop:im=im.crop(crop)
 if im.mode=='RGBA':
  box=im.getchannel('A').point(lambda x:255 if x>24 else 0).getbbox();im=im.crop((max(0,box[0]-8),max(0,box[1]-8),min(im.width,box[2]+8),min(im.height,box[3]+8)))
 im.thumbnail(maxsize,Image.Resampling.LANCZOS)
 dst=root/dst;dst.parent.mkdir(parents=True,exist_ok=True);im.save(dst,quality=90,method=5) if dst.suffix=='.webp' else im.save(dst,optimize=True)
 rows.append({'runtime':str(dst.relative_to(root)),'master':p.name,'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),'masterSHA256':hashlib.sha256(p.read_bytes()).hexdigest(),'dimensions':list(im.size),'source':'original commissioned for Alder Basin, no external franchise art'})
D='assets/world/dressing/';P='assets/cinematic/portraits/';S='assets/sprites/'
export('exec-1150af9d-fffb-48ee-96fd-b9bd94f17e9f.png',D+'alder-house.png',(768,768))
export('exec-73204a74-9bd2-44d9-891b-47895bd4c734.png',D+'alder-foundation.png',(640,640))
export('exec-f1b6e985-3482-4b4e-bfb8-42a1fe1576d4.png',D+'alder-kettle.png',(416,416))
export('exec-4c79dbde-7a61-47b7-8f97-ba0282dbce70.png',P+'theo.webp',(640,640))
export('exec-e07a90ce-6c30-4d69-9015-9afa3f1b5b8e.png',S+'map-theo.png',(192,192))
export('exec-85f168d1-4b80-46e2-9f14-a70be6e578e0.png',P+'elsie.webp',(640,640),(0,0,960,1024))
export('exec-85f168d1-4b80-46e2-9f14-a70be6e578e0.png',S+'map-elsie.png',(192,192),(960,0,1536,1024))
export('exec-712a74dc-d45c-4b4d-b148-719b873a38d0.png','assets/cinematic/illustrations/alder-orchard.webp',(1472,1472))
(root/'data/alder-art-manifest.json').write_text(json.dumps({'assets':rows,'authority':'Chapter 01 Ordinary Things / original generated master sources archived, derivative exports only'},indent=2)+'\n')
print([(r['runtime'],r['dimensions']) for r in rows])
