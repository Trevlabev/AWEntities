from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import hashlib,json
r=Path(__file__).parent;dest=r/'integration/assets/world/dressing';dest.mkdir(parents=True,exist_ok=True)
items=[]
for p in sorted((r/'renders').glob('*.png')):
 im=Image.open(p).convert('RGBA');bbox=im.getchannel('A').point(lambda x:255 if x>10 else 0).getbbox();assert bbox
 im=im.crop(bbox);im.thumbnail((440,440),Image.Resampling.LANCZOS)
 frame=Image.new('RGBA',(im.width+8,im.height+8));frame.paste(im,(4,4))
 target=dest/p.name;frame.save(target,optimize=True)
 master=r/'source'/p.with_suffix('.blend').name
 sha=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
 items.append({'id':p.stem,'source':str(master.relative_to(r)),'source_sha':sha(master),'full_render_sha':sha(p),'runtime_sha':sha(target),'runtime_size':list(frame.size),'provenance':'Original GKL Blender geometry and material work; no external art.'})
(r/'manifest.json').write_text(json.dumps({'source_baseline':'28e7a645e5ab849d537487b3a456a73f8e95d73a','purpose':'Three distinct lab terminal banks; scene-only; bound-pod state stays native','assets':items},indent=2)+'\n')
sheet=Image.new('RGB',(900,300),(30,32,34));d=ImageDraw.Draw(sheet)
for i,a in enumerate(items):
 im=Image.open(dest/(a['id']+'.png'));im.thumbnail((280,244));x=i*300
 sheet.paste(im,(x+(300-im.width)//2,8),im);d.text((x+10,260),a['id'],fill='white')
sheet.save(r/'contact-sheet.jpg',quality=96)
print('Runtime assets',len(items))
