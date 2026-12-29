from pathlib import Path
from PIL import Image
import hashlib,json,sys
root=Path(__file__).resolve().parents[2];masters=Path(sys.argv[1]);assets=root/'assets/world/dressing'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
names=['speaker-active','speaker-silent','departures','departures-cancelled','lost-shelves','ticket-booth']
bounds={}
for group in [names[:2],names[2:4],names[4:5],names[5:]]:
 boxes=[Image.open(masters/(x+'.png')).convert('RGBA').getchannel('A').getbbox() for x in group]
 b=(min(x[0] for x in boxes),min(x[1] for x in boxes),max(x[2] for x in boxes),max(x[3] for x in boxes))
 bounds.update({x:b for x in group})
rows=[]
for key in names:
 p=masters/(key+'.png');m=masters/(key+'.blend');dst=assets/('station-'+key+'.png')
 im=Image.open(p).convert('RGBA').crop(bounds[key]);im.thumbnail((512,512),Image.Resampling.LANCZOS)
 assert im.getchannel('A').getextrema()==(0,255);im.save(dst,optimize=True)
 rows.append(dict(id='station-'+key,runtime=str(dst.relative_to(root)),runtimeSHA256=sha(dst),dimensions=im.size,source=m.name,sourceSHA256=sha(m),render=p.name,renderSHA256=sha(p),license='First-party GreenKappa Labs. Editable sources preserved owner-only.',status='rendered/exported'))
(root/'data/station-realization-manifest.json').write_text(json.dumps({'schema':1,'assets':rows,'notes':'Period railway props replacing active schematic markers; pose versions derive only from actual state. Runtime collision remains unchanged.'},indent=2)+'\n')
