from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,hashlib,json,sys
q=Path(__file__).parent;root=q.parent.parent
master=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else q/'shoreline-original-master.png'
# current scratch path is one directory above recovered-awe
assert master.exists()
source=Image.open(master).convert('RGBA')
props=q/'props';props.mkdir(exist_ok=True)
specs={'shore-sedge':(0,0,775,585),'shore-cattails':(795,0,1536,585),'shore-slate':(0,590,710,1024),'shore-litter':(710,590,1536,1024)}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
rows=[];sheet=Image.new('RGB',(1000,320),'#202829');d=ImageDraw.Draw(sheet)
for i,(name,box) in enumerate(specs.items()):
 crop=np.array(source.crop(box))
 crop[:,:,3][crop[:,:,3]<8]=0;crop[:,:,:3][crop[:,:,3]==0]=0
 m=Image.fromarray(crop,'RGBA');m=m.crop(m.getbbox())
 m.thumbnail((384,384),Image.Resampling.LANCZOS);c=Image.new('RGBA',(m.width+8,m.height+8));c.alpha_composite(m,(4,4))
 p=props/(name+'.png');c.save(p,compress_level=6)
 rows.append({'asset':p.name,'source_sha256':sha(master),'sha256':sha(p),'size':list(c.size),'bbox':list(c.getbbox()),'preprocessing':'crop transparent original asset, remove alpha below 8, preserve fine edges, downsample crop, four pixel pad'})
 t=c.copy();t.thumbnail((220,265));sheet.paste(t,(i*250+(250-t.width)//2,280-t.height),t);d.text((i*250+12,291),name,fill='#dbe3dc')
sheet.save(q/'props-review.jpg',quality=92)
(q/'prop-manifest.json').write_text(json.dumps(rows,indent=2)+'\n')
print('Four PNGs',[(r['asset'],r['size']) for r in rows])
