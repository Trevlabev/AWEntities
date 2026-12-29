"""Export original transparent creature concept sheets without altering source."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np, hashlib,json,sys
ROOT=Path(__file__).resolve().parents[2]
src=Path(sys.argv[1]);out=ROOT/'assets/sprites'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
# The original masters have asymmetric staging. Cell boundaries are inspected,
# not assumed from a grid. Keep the same size reference and foot anchor per creature.
rows=[
 ('AWE-031','pebblift-bristlet.png',[(0,0,515,512),(515,0,1000,512),(1000,0,1536,512)]),
 ('AWE-043','pebblift-bristlet.png',[(0,512,515,1024),(515,512,980,1024),(980,512,1536,1024)]),
 ('AWE-049','loopling-misfit.png',[(0,0,512,512),(512,0,975,512),(975,0,1536,512)]),
 ('AWE-055','loopling-misfit.png',[(0,512,505,1024),(505,512,942,1024),(942,512,1536,1024)]),
]
manifest=[];sheet=Image.new('RGB',(900,1100),(23,29,34));d=ImageDraw.Draw(sheet)
for ri,(id,name,boxes) in enumerate(rows):
 master=Image.open(src/name).convert('RGBA');crops=[]
 for box in boxes:
  a=np.asarray(master.crop(box)).copy();a[:,:,3][a[:,:,3]<10]=0
  im=Image.fromarray(a,'RGBA');bounds=im.getchannel('A').getbbox()
  im=im.crop(bounds);crops.append(im)
 scale=min(1.16,480/max(i.width for i in crops),480/max(i.height for i in crops))
 # The same source-space scale carries through all authored frames and directions.
 for ci,(im,pose) in enumerate(zip(crops,('front','back','front-action'))):
  im=im.resize((round(im.width*scale),round(im.height*scale)),Image.Resampling.LANCZOS)
  plate=Image.new('RGBA',(512,512));plate.alpha_composite(im,((512-im.width)//2,500-im.height))
  path=out/(id+'-'+pose+'.png') if ci<2 else out/'action'/(id+'-'+pose+'.png')
  plate.save(path,optimize=True)
  manifest.append(dict(id=id,pose=pose,file=str(path.relative_to(ROOT)),sha256=sha(path),master=name,master_sha256=sha(src/name),crop=boxes[ci]))
  if ci==0:
   icon=out/(id+'-icon.png');plate.resize((64,64),Image.Resampling.LANCZOS).save(icon,optimize=True)
   manifest.append(dict(id=id,pose='icon',file=str(icon.relative_to(ROOT)),sha256=sha(icon),master=name,master_sha256=sha(src/name)))
  p=plate.resize((250,250),Image.Resampling.LANCZOS);sheet.paste(p,(ci*300+25,ri*275),p);d.text((ci*300+20,ri*275+253),id+' '+pose,fill='white')
(ROOT/'data/four-affinity-art-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
sheet.save(src.parent/'art-review.jpg',quality=95)
