"""Convert exact authored Blender renders to optimized runtime originals."""
import hashlib,json,sys
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[2]
src=Path(sys.argv[1]);runtime=root/'assets/world/dressing';rows=[]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for key in ['dark-underpass','dark-signal-house','underpass-service-lamp','underpass-chalk-mark','dark-walkway-grate','signal-house-speaker-relay','signal-house-exit-breaker','signal-house-patchboard']:
 if key in ['dark-underpass','dark-signal-house']:
  p=src/('floor-'+key+'.png');master=src/(key+'-floor.blend');q=runtime/(p.stem+'.webp')
  Image.open(p).convert('RGB').save(q,quality=92,method=6)
 else:
  p=src/(key+'.png');master=src/(key+'.blend');q=runtime/p.name
  im=Image.open(p).convert('RGBA');im=im.crop(im.getbbox());im.thumbnail((384,384),Image.Resampling.LANCZOS);im.save(q,optimize=True)
 rows.append({'asset':p.stem,'runtime':str(q.relative_to(root)),'runtimeSha256':sha(q),'source':master.name,'sourceSha256':sha(master),'render':p.name,'renderSha256':sha(p),'runtimeSize':Image.open(q).size,'provenance':'GreenKappa Labs original Blender production. Editable masters preserved privately.','status':'exported'})
(root/'data/dark-expansion-art-manifest.json').write_text(json.dumps({'schema':1,'assets':rows},indent=2)+'\n')
