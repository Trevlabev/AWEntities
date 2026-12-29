from pathlib import Path
from PIL import Image
import numpy as np,hashlib,json,sys
root=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path(__file__).resolve().parent
src=root/'sources';out=root/'runtime';out.mkdir(exist_ok=True)
rows=[]
specs={
 'room-detail-atlas.png': [('motel-writing-desk',(0,0,720,590)),('motel-bookcase',(720,0,1312,590)),('motel-key-rack',(0,590,720,1199)),('directorate-punch-clock',(720,590,1312,1199))],
}
if (src/'guest-and-lab-atlas.png').exists():
 w,h=Image.open(src/'guest-and-lab-atlas.png').size
 specs['guest-and-lab-atlas.png']=[('motel-bed',(0,0,632,580)),('lab-bench',(632,0,w,580)),('bureau-filing-cabinet',(0,580,632,h)),('bureau-server-bank',(632,580,w,h))]
# Architecture sheet is separately defined after original visual inspection.
if (src/'partition-detail-atlas.png').exists():
 im=Image.open(src/'partition-detail-atlas.png');w,h=im.size
 specs['partition-detail-atlas.png']=[('bureau-partition-end',(0,0,w//2,770)),('motel-partition-end',(w//2,0,w,770)),('bureau-partition-horizontal',(0,770,w//2,h)),('motel-partition-horizontal',(w//2,770,w,h))]
for name,assets in specs.items():
 img=Image.open(src/name).convert('RGBA')
 for key,box in assets:
  a=np.array(img.crop(box));a[:,:,3][a[:,:,3]<12]=0
  im=Image.fromarray(a);bbox=im.getchannel('A').getbbox()
  assert bbox and im.getchannel('A').getextrema()[0]==0
  im=im.crop(bbox);im.thumbnail((640,640),Image.Resampling.LANCZOS)
  path=out/('detail-'+key+'.png');im.save(path,optimize=True)
  rows.append({'asset':path.name,'source':name,'sourceSHA256':hashlib.sha256((src/name).read_bytes()).hexdigest(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'width':im.width,'height':im.height,'provenance':'original generated for GreenKappa Labs','status':'source and runtime export only; native integration pending'})
(root/'manifest.json').write_text(json.dumps(rows,indent=2))
# Keep the canonical cutaway body footprint exactly. Material from matching
# original painted column is applied within the pre-existing alpha silhouette.
from PIL import ImageEnhance
for family in ['bureau','motel']:
 source=src/('partition-'+family+'-vertical-body.png')
 original=Image.open(source).convert('RGBA').resize((192,192),Image.Resampling.NEAREST)
 material=Image.open(out/('detail-'+family+'-partition-horizontal.png')).convert('RGB')
 # A central opaque part of the front panel, without capped edges.
 tex=material.crop((int(material.width*.13),int(material.height*.24),int(material.width*.82),int(material.height*.8))).resize((192,192),Image.Resampling.LANCZOS)
 old=np.asarray(original,dtype=np.float32);t=np.asarray(tex,dtype=np.float32)
 lum=old[:,:,:3].mean(axis=2);gain=(lum/(t.mean()+1)).clip(.28,1.7)
 old[:,:,:3]=np.clip(.28*old[:,:,:3]+.72*t*gain[:,:,None],0,255)
 dest=out/('detail-'+family+'-partition-vertical.png');Image.fromarray(old.astype('uint8')).save(dest,optimize=True)
 rows.append({'asset':dest.name,'source':source.name,'sourceSHA256':hashlib.sha256(source.read_bytes()).hexdigest(),'materialMaster':'partition-detail-atlas.png','sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'width':192,'height':192,'provenance':'original authored material on exact existing alpha silhouette','status':'source and runtime export only; native integration pending'})
(root/'manifest.json').write_text(json.dumps(rows,indent=2))
# Narrative-critical key rack: canonical old art displays 12 hook positions,
# 11 occupied plus an empty final hook. The generated concept had only eight.
# Retain the original cabinet frame, rearrange the original painted compartments
# into exactly six per row and keep the final hook empty. The separate
# canonical Key XIII sprite and placement state remain independent.
rack=out/'detail-motel-key-rack.png';im=Image.open(rack).convert('RGBA')
assert im.size==(499,561)
top=[(52,146,150,315),(150,146,250,315),(250,146,349,315),(349,146,447,315)]
bottom=[(52,327,150,496),(150,327,250,496),(250,327,349,496),(349,327,447,496)]
original=im.copy()
for i in range(6):
 x1=52+round(i*395/6);x2=52+round((i+1)*395/6)
 for j,boxes in enumerate([top,bottom]):
  cell=original.crop(boxes[i%4]).resize((x2-x1,169),Image.Resampling.LANCZOS)
  if j==1 and i==5:
   # Preserve rail and empty brass hook, replace dangling key with dark wood.
   wood=Image.open(out/'detail-motel-partition-horizontal.png').convert('RGBA')
   wo=wood.crop((int(wood.width*.2),int(wood.height*.3),int(wood.width*.48),int(wood.height*.72))).resize((x2-x1-10,131),Image.Resampling.LANCZOS)
   wo=ImageEnhance.Brightness(wo).enhance(.52)
   cell.alpha_composite(wo,(5,33))
  im.alpha_composite(cell,(x1,146 if j==0 else 327))
im.save(rack,optimize=True)
for row in rows:
 if row['asset']==rack.name:row.update(sha256=hashlib.sha256(rack.read_bytes()).hexdigest(),canonicalHookCount=12,occupiedHooks=11,emptyHooks=1)
(root/'manifest.json').write_text(json.dumps(rows,indent=2))
# Matching physical door-frame pairs: same canvas and foot anchor regardless
# of whether the actual canonical route is open or secured.
doors=src/'doorway-atlas.png'
if doors.exists():
 atlas=Image.open(doors).convert('RGBA');w,h=atlas.size
 for name,y0,y1 in [('motel',0,615),('bureau',615,h)]:
  pair=[]
  for state,x0,x1 in [('open',0,w//2),('secured',w//2,w)]:
   im=atlas.crop((x0,y0,x1,y1));ar=np.array(im);ar[:,:,3][ar[:,:,3]<12]=0;im=Image.fromarray(ar)
   im=im.crop(im.getchannel('A').getbbox());pair.append((state,im))
  mw=max(im.width for _,im in pair);mh=max(im.height for _,im in pair)
  for state,im in pair:
   plate=Image.new('RGBA',(mw,mh));plate.alpha_composite(im,((mw-im.width)//2,mh-im.height))
   plate.thumbnail((640,640),Image.Resampling.LANCZOS)
   name_out=f'detail-recessed-{name}-north-{state}.png';dest=out/name_out;plate.save(dest,optimize=True)
   rows.append({'asset':name_out,'source':doors.name,'sourceSHA256':hashlib.sha256(doors.read_bytes()).hexdigest(),'sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'width':plate.width,'height':plate.height,'state':state,'provenance':'original authored paired portal','status':'source and runtime export only; native integration pending'})
(root/'manifest.json').write_text(json.dumps(rows,indent=2))
