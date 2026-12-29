"""Export the seven runtime images from approved Blender masters / renders.
Usage: python export_runtime.py INITIAL_RENDERS [REFINED_FLOOR_RENDERS].
Master .blend files and full-resolution renders remain in the private archive.
"""
import hashlib,json,sys
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[2]
src=Path(sys.argv[1]);floors=Path(sys.argv[2]) if len(sys.argv)>2 else src
runtime=root/'assets/world/dressing';rows=[]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for key in ['astral-archive','astral-gallery','astral-tribunal','astral-position-archive','astral-lens-near','astral-lens-far','astral-witness-pillar']:
 if key in ['astral-archive','astral-gallery','astral-tribunal']:
  p=floors/('floor-'+key+'.png');master=floors/(key+'-floor.blend');q=runtime/(p.stem+'.webp')
  Image.open(p).convert('RGB').save(q,quality=92,method=6)
 else:
  p=src/(key+'.png');master=src/(key+'.blend');q=runtime/p.name
  im=Image.open(p).convert('RGBA');im=im.crop(im.getbbox());im.thumbnail((384,384),Image.Resampling.LANCZOS);im.save(q,optimize=True)
 rows.append({'asset':p.stem,'runtime':str(q.relative_to(root)),'runtimeSha256':sha(q),'source':master.name,'sourceSha256':sha(master),'render':p.name,'renderSha256':sha(p),'runtimeSize':Image.open(q).size,'provenance':'GreenKappa Labs original Blender production; authored geometry, materials and render; editable masters preserved privately','status':'exported'})
(root/'data/astral-expansion-art-manifest.json').write_text(json.dumps({'schema':1,'assets':rows},indent=2)+'\n')
