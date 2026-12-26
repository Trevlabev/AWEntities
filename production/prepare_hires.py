"""Recover native-resolution derivatives from the private, approved original art archive."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageOps,ImageEnhance
import numpy as np,json,hashlib,sys,random
r=Path(sys.argv[1]).resolve()/'assets'; p=Path(sys.argv[2]).resolve()
records=[]
def sha(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def source(f,expected):assert sha(f)==expected, f;return Image.open(f).convert('RGBA')
def crop(im,box):
 c=im.crop(tuple(box));c.putalpha(c.getchannel('A').point(lambda v:255 if v>=180 else 0));return c.crop(c.getbbox())
def emit(im,dest,src):
 f=p/dest;im.save(f,optimize=True);records.append({'path':dest,'size':list(im.size),'sha256':sha(f),'master':str(src.name),'masterSha256':sha(src)})
def crisp(c,maxsize):
 c.thumbnail(maxsize,Image.Resampling.BOX);c.putalpha(c.getchannel('A').point(lambda a:255 if a>=110 else 0));return c
for row in json.load(open(r/'world/metadata/world-manifest.json')):
 if not row.get('source'):continue
 f=r/'world/master'/row['source'];c=crisp(crop(source(f,row['sourceSha256']),row['crop']),(256,256));emit(c,'assets/world/'+row['id']+'.png',f)
for row in json.load(open(r/'map-art-manifest.json')):
 f=r/'master'/row['source'];c=crisp(crop(source(f,row['source_sha256']),row['source_cell']),(192,192));emit(c,'assets/sprites/map-'+row['id']+'.png',f)
groups={}
for row in json.load(open(r/'sprite-manifest.json')):
 if row['view']=='icon':continue
 f=r/'master'/row['source']; c=crop(source(f,row['source_sha256']),row['source_cell']);groups.setdefault(row['id'],{})[row['view']]=(f,c)
for id,views in groups.items():
 scale=min(1,234/max(max(c.size) for f,c in views.values()))
 for view,(f,c) in views.items():
  c=c.resize((round(c.width*scale),round(c.height*scale)),Image.Resampling.BOX);c.putalpha(c.getchannel('A').point(lambda v:255 if v>=110 else 0)); im=Image.new('RGBA',(256,256));im.alpha_composite(c,((256-c.width)//2,246-c.height));emit(im,'assets/sprites/'+id+'-'+view+'.png',f)
  if view=='front':emit(im.resize((64,64),Image.Resampling.BOX),'assets/sprites/'+id+'-icon.png',f)
f=r/'master/agent-walk-original.png';im=Image.open(f).convert('RGBA');w,h=im.size
for y,d in enumerate(['down','left','right','up']):
 for x in range(4):
  a=np.array(im.crop((x*w//4,y*h//4,(x+1)*w//4,(y+1)*h//4)));rr,g,b=[a[:,:,k].astype(float) for k in range(3)];bg=((rr>160)&(b>120)&(g<rr*.48)&(g<b*.5))|((rr>g*1.45+12)&(b>g*1.45+12)&(rr>40)&(b>35)&(rr<1.65*b)&(b<1.5*rr));a[bg]=0;c=Image.fromarray(a);c=c.crop(c.getbbox());c.thumbnail((120,164),Image.Resampling.BOX);o=Image.new('RGBA',(128,192));o.alpha_composite(c,((128-c.width)//2,180-c.height));emit(o,f'assets/sprites/agent-walk-{d}-{x}.png',f)
f=r/'master/material-atlas-original.png';im=Image.open(f).convert('RGB')
names=['concrete','terrazzo','steel','walnut','motel-rug','grass','asphalt','gravel','anomaly','water','pine','linoleum','archive','grate','ornamental-rug','cracked']
mats={}
for i,n in enumerate(names):
 x,y=i%4,i//4;w,h=im.size;c=im.crop((x*w//4+2,y*h//4+2,(x+1)*w//4-2,(y+1)*h//4-2));mats[n]=c;emit(c.resize((128,128),Image.Resampling.LANCZOS),'assets/sprites/material-'+n+'.png',f)
mapping={'wood':'walnut','hall':'linoleum','lab':'terrazzo'}
atlas=Image.new('RGB',(528,192))
for key,(x,y) in json.load(open(p/'data/tiles.json')).items():
 _,n,v=key.split('-');c=mats[mapping.get(n,n)];v=int(v);w,h=c.size;offset=(v%2)*w//8,(v//2)*h//8;cropbox=(offset[0],offset[1],offset[0]+w*3//4,offset[1]+h*3//4);c=c.crop(cropbox).resize((48,48),Image.Resampling.LANCZOS);c=ImageEnhance.Brightness(c).enhance(.78)
 if n in ['concrete','lab','hall','archive','steel','wood']:
  d=ImageDraw.Draw(c);d.line((0,47,47,47),fill=(35,38,43));d.line((47,0,47,47),fill=(35,38,43))
 atlas.paste(c,(x*48,y*48))
emit(atlas,'assets/terrain_atlas.png',f)
f=r/'master/battle-environments-original.png';im=Image.open(f).convert('RGB')
for i,n in enumerate(['hq','lab','forest','motel','hall','anomaly']):
 x,y=i%2,i//2;c=im.crop((round(x*im.width/2),round(y*im.height/3),round((x+1)*im.width/2),round((y+1)*im.height/3)));w=min(960,c.width);c=ImageOps.fit(c,(w,round(w*.6)),Image.Resampling.LANCZOS);emit(c,'assets/sprites/battle-'+n+'.webp',f)
(p/'data/native-hires-manifest.json').write_text(json.dumps(records,indent=2)); print('Rebuilt',len(records),'native art derivatives directly from original master sources')
