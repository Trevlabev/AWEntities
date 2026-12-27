"""Normalize only the newly authored alpha-bearing encounter sprite sheets."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageChops
import hashlib,json,sys,shutil
root=Path(__file__).resolve().parents[1]
masters=root/'production/source-masters';masters.mkdir(exist_ok=True)
runtime=root/'assets/encounter';runtime.mkdir(exist_ok=True)
sha=lambda p:hashlib.sha256(Path(p).read_bytes()).hexdigest()
groups=[
 ('anchors',Path(sys.argv[1]),3,2,['anchor-standard','anchor-harmonic','anchor-isolation','anchor-dimensional','anchor-material','anchor-case']),
 ('effects',Path(sys.argv[2]),4,3,['vfx-memetic','vfx-patterned','vfx-astral','vfx-art','vfx-mold','vfx-threshold','vfx-darkness','vfx-altered','vfx-entropy','vfx-broadcast','vfx-neutral','vfx-resonance'])
]
if len(sys.argv)>3:groups.append(("extra-effects",Path(sys.argv[3]),3,2,["vfx-light","vfx-telekinetic","vfx-temporal","vfx-dream","vfx-paranatural","vfx-paradox"]))
records=[]
for group,source,cols,rows,names in groups:
 im=Image.open(source).convert('RGBA')
 assert im.getchannel('A').getextrema()[0]==0, 'Source needs a real transparent background'
 master=masters/(group+'-original.png');shutil.copyfile(source,master);w,h=im.size
 for i,name in enumerate(names):
  x,y=i%cols,i//cols;box=(x*w//cols,y*h//rows,(x+1)*w//cols,(y+1)*h//rows)
  cell=im.crop(box);alpha=cell.getchannel('A')
  # Remove low-alpha generated borders and smoothly feather cell edges; no
  # opaque rectangular halos or neighbouring sprite leakage.
  f=Image.new('L',cell.size);draw=ImageDraw.Draw(f);margin=14 if group!='anchors' else 4
  for inset in range(margin+1):
   draw.rectangle((inset,inset,cell.width-1-inset,cell.height-1-inset),fill=round(255*inset/margin))
  alpha=ImageChops.multiply(alpha.point(lambda a:0 if a<=8 else round((a-8)*255/247)),f)
  cell.putalpha(alpha);bounds=alpha.point(lambda x:255 if x>=12 else 0).getbbox()
  assert bounds and min(bounds[2]-bounds[0],bounds[3]-bounds[1])>=18,(name,bounds)
  # Preserve soft alpha, and inspect the original cell boundaries separately.
  cell=cell.crop(bounds);cell.thumbnail((232,232),Image.Resampling.LANCZOS)
  out=Image.new('RGBA',(256,256));out.alpha_composite(cell,((256-cell.width)//2,(256-cell.height)//2))
  dest=runtime/(name+'.png');out.save(dest,optimize=True)
  records.append({'id':name,'runtime':'res://assets/encounter/'+dest.name,'source':master.name,'master_sha256':sha(master),'runtime_sha256':sha(dest),'cell':list(box),'alpha_crop':list(bounds),'dimensions':[256,256],'provenance':'original generated first-party GreenKappa Labs private development artwork'})
(root/'data/encounter-art-manifest.json').write_text(json.dumps(records,indent=2))
print('Prepared',len(records),'original alpha sprites')
