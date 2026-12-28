"""Original production derivative of GreenKappa's field technician sprite.
Merrin has a rust rescue jacket, slate watch cap, distinct collar and name tag.
Portrait uses the same pixel art, not a fabricated high-detail illustration."""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,hashlib,json
root=Path(__file__).resolve().parents[1];s=root/'assets/sprites';src=s/'map-tech.png';im=Image.open(src).convert('RGBA');a=np.array(im)
y,x=np.indices(a.shape[:2]);r,g,b=a[:,:,0].astype(float),a[:,:,1].astype(float),a[:,:,2].astype(float);alpha=a[:,:,3]>0
# Green cloth only (not skin or radio). Preserve source lighting and contours.
mask=alpha&(y>61)&(y<130)&(g>=r*.86)&(g>b*1.16)&(r/b.clip(1,255)<1.6)&(g<145)
l=(r+g+b)/3;a[mask,:3]=np.stack((np.clip(l*1.47,0,255),l*.83,l*.58),axis=-1)[mask]
# Muted blue watch cap, warm leather brim preserved. Original cap tree mark becomes simple radio slash.
cap=alpha&(y<40)&(r>65)&(g>45)&(r>=g)&(g>b)
a[cap,:3]=np.stack((l*.66,l*.87,np.minimum(l*1.02,255)),axis=-1)[cap]
out=Image.fromarray(a);d=ImageDraw.Draw(out)
d.line((42,8,50,15),fill='#d2c6a2',width=1);d.line((41,10,48,17),fill='#d2c6a2',width=1)
d.rectangle((55,82,60,84),fill='#d1c09a');d.line((55,85,60,85),fill='#553c2c')
out.save(s/'map-merrin.png')
actors=s/'actors';actors.mkdir(exist_ok=True)
for pose in ['idle','talk','concern','step']:
 p=out.copy();pd=ImageDraw.Draw(p)
 if pose=='talk':pd.ellipse((45,57,50,59),fill='#71483d')
 if pose=='concern':pd.line((43,59,51,58),fill='#774b40',width=1)
 if pose=='step':
  # A tiny grounded foot shift using only the original foot pixels.
  foot=p.crop((17,167,76,192));p.paste((0,0,0,0),(17,167,76,192));p.alpha_composite(foot,(18,167))
 p.save(actors/f'merrin-{pose}.png')
p=Image.new('RGBA',(256,256),(21,40,46,255));dd=ImageDraw.Draw(p)
for yy in range(0,256,7):dd.line((0,yy,256,yy),fill=(30,53,58,255),width=1)
crop=out.crop((4,0,88,112));crop=crop.resize((189,252),Image.Resampling.NEAREST);p.alpha_composite(crop,(34,4));pp=root/'assets/cinematic/portraits/merrin.webp';p.convert('RGB').save(pp,'WEBP',quality=95)
files=[s/'map-merrin.png',pp,*[actors/f'merrin-{k}.png' for k in ['idle','talk','concern','step']]]
(root/'data/merrin-art.json').write_text(json.dumps({'source':str(src.relative_to(root)),'sourceSha256':hashlib.sha256(src.read_bytes()).hexdigest(),'derivatives':[{'file':str(f.relative_to(root)),'sha256':hashlib.sha256(f.read_bytes()).hexdigest()} for f in files]},indent=2)+'\n')
