from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,hashlib,json,sys
root=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path(__file__).resolve().parent
out=root/'runtime';(out/'action').mkdir(parents=True,exist_ok=True)
masters={'idle':[(0,0,623,456),(623,0,1246,456),(0,456,623,1263),(623,456,1246,1263)],'alert':[(0,0,623,488),(623,0,1246,488),(0,488,623,1263),(623,488,1246,1263)],'action':[(0,0,590,510),(590,0,1246,510),(0,510,614,1263),(614,510,1246,1263)]}
ids=[('AWE-083','front'),('AWE-083','back'),('AWE-084','front'),('AWE-084','back')];rows=[]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
for stage,boxes in masters.items():
 src=root/'sources'/(stage+'.png');master=Image.open(src).convert('RGBA')
 for (id,side),box in zip(ids,boxes):
  a=np.array(master.crop(box));alpha=a[:,:,3];r,g,b=[a[:,:,i].astype(np.int16) for i in range(3)]
  fringe=(alpha<180)&(((r-g>95)&(r-b>90))|((r-b>110)&(g-b>110)))
  a[:,:,3][fringe|(alpha<8)]=0;im=Image.fromarray(a,'RGBA');im=im.crop(im.getchannel('A').getbbox())
  im.thumbnail((484,430 if id=='AWE-083' else 484),Image.Resampling.LANCZOS)
  plate=Image.new('RGBA',(512,512));plate.alpha_composite(im,((512-im.width)//2,500-im.height))
  path=out/(id+'-'+side+'.png') if stage=='idle' else out/'action'/(id+'-'+side+'-'+stage+'.png')
  plate.save(path,optimize=True);rows.append(dict(id=id,side=side,stage=stage,file=str(path.relative_to(out)),sha256=sha(path),source=src.name,sourceSHA256=sha(src)))
  if stage=='idle' and side=='front':
   icon=out/(id+'-icon.png');plate.resize((64,64),Image.Resampling.LANCZOS).save(icon,optimize=True);rows.append(dict(id=id,stage='icon',file=icon.name,sha256=sha(icon),source=src.name,sourceSHA256=sha(src)))
(root/'manifest.json').write_text(json.dumps(rows,indent=2))
sheet=Image.new('RGB',(1024,820),(25,30,35));d=ImageDraw.Draw(sheet)
for y,stage in enumerate(masters):
 for i,(id,side) in enumerate(ids):
  path=out/(id+'-'+side+'.png') if stage=='idle' else out/'action'/(id+'-'+side+'-'+stage+'.png')
  im=Image.open(path);im.thumbnail((240,240));sheet.paste(im,(i*256+8,y*270+4),im);d.text((i*256+10,y*270+247),id+' '+side+' '+stage,fill='white')
sheet.save(root/'pose-review.jpg',quality=94)
