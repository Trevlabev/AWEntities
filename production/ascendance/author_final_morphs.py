from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np, scipy.ndimage as nd, math, hashlib, json, argparse
# Adapt the supplied first-party METAMORPH production method with two distinct phase fields.
parser=argparse.ArgumentParser(description='Build two first-party evolution atlases from approved existing sprite masters.')
parser.add_argument('--runtime-sprites',type=Path,required=True)
parser.add_argument('--production-dir',type=Path,required=True)
args=parser.parse_args()
R=args.production_dir.resolve();SRC=args.runtime_sprites.resolve()
N=256;Y,X=np.mgrid[:N,:N].astype(np.float32);x=(X-128)/128;y=(Y-128)/128;radius=np.sqrt(x*x+y*y);angle=np.arctan2(y,x)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):
 i=Image.open(p).convert('RGBA')
 return i.resize((N,N),Image.Resampling.LANCZOS) if i.size!=(N,N) else i
def premul(im):
 a=np.asarray(im).astype(np.float32)/255;a[:,:,:3]*=a[:,:,3:4];return a
def sample(a,xx,yy):
 return np.stack([nd.map_coordinates(a[:,:,k],[yy,xx],order=1,mode='constant',cval=0) for k in range(4)],-1)
def bbox(im):
 l,t,r,b=im.getbbox();return np.array([(l+r)/2,(t+b)/2,r-l,b-t])
def ease(z):return z*z*(3-2*z)
def transition(A,B,ia,ib,style,t):
 u=ease(t);q=math.sin(math.pi*t);a,b=bbox(ia),bbox(ib);mid=a*(1-u)+b*u
 ux=(X-mid[0])/max(mid[2],1);uy=(Y-mid[1])/max(mid[3],1)
 if style=='Telekinetic':
  # Stone fragments shift around the eye through a curved gravity front.
  front=.10+.80*np.sqrt((ux*.86)**2+(uy*1.28)**2)+.08*np.sin(angle*3)
  dx=9*q*np.sin(angle+u*math.tau)*np.clip(radius,0,1);dy=-9*q*np.cos(angle+u*math.tau)*np.clip(radius,0,1)
  col=np.array((170,202,248),dtype=np.float32)/255
 else:
  # Successor's locomotion appears ahead of the original, as if the footprint forms first.
  front=.42+.62*ux+.13*np.sin(uy*13+ux*6);dx=8*q*np.sin(uy*8);dy=4*q*np.cos(ux*10)
  col=np.array((132,230,173),dtype=np.float32)/255
 front=np.clip(front,.06,.94)
 alpha=ease(np.clip((u-front+.13)/.26,0,1))[...,None]
 SA=sample(A,ux*a[2]+a[0]+dx*u,uy*a[3]+a[1]+dy*u)
 SB=sample(B,ux*b[2]+b[0]-dx*(1-u),uy*b[3]+b[1]-dy*(1-u))
 c=SA*(1-alpha)+SB*alpha
 band=np.exp(-((u-front)/.06)**2)*q;sil=np.maximum(SA[:,:,3],SB[:,:,3]);rim=np.clip(band*sil*.6,0,.62)
 c[:,:,:3]=c[:,:,:3]*(1-rim[...,None])+rim[...,None]*col*c[:,:,3:4]
 edge=nd.maximum_filter(sil,3)-nd.minimum_filter(sil,3);halo=np.clip(edge*band*.45,0,.45)
 c[:,:,:3]+=col*halo[...,None]*(1-c[:,:,3:4]);c[:,:,3]+=halo*(1-c[:,:,3])
 rgb=np.divide(c[:,:,:3],np.maximum(c[:,:,3:4],1e-6))
 return Image.fromarray(np.uint8(np.clip(np.concatenate([rgb,c[:,:,3:4]],axis=-1),0,1)*255+.5),'RGBA')
canvas=Image.new('RGB',(1024,420),'#18232b');draw=ImageDraw.Draw(canvas);records=[]
for row,(f,to,sty) in enumerate([('AWE-032','AWE-033','Telekinetic'),('AWE-044','AWE-045','Paranatural')]):
 ap=SRC/f'{f}-front.png';bp=R/f'{to}-front.png';ia=read(ap);ib=read(bp);A=premul(ia);B=premul(ib)
 frames=[ia]+[transition(A,B,ia,ib,sty,k/19) for k in range(1,19)]+[ib]
 atlas=Image.new('RGBA',(1280,1024))
 for k,frame in enumerate(frames):atlas.paste(frame,((k%5)*256,(k//5)*256))
 p=R/f'{f}-to-{to[-3:]}.png';atlas.save(p,optimize=True);check=Image.open(p);assert np.array_equal(np.asarray(check.crop((0,0,256,256))),np.asarray(ia));assert np.array_equal(np.asarray(check.crop((1024,768,1280,1024))),np.asarray(ib))
 for j,k in enumerate([0,4,8,12,16,19]):
  frame=frames[k].copy();frame.thumbnail((166,166));canvas.paste(frame,(j*170,row*210+26),frame)
 draw.text((8,row*210+5),f'{f} -> {to} / {sty}',fill='white')
 records.append(dict(source=f,target=to,affinity=sty,source_sha256=sha(ap),target_sha256=sha(bp),atlas=p.name,sha256=sha(p),frames=20,columns=5,frame_size=256,endpoint_check=True))
canvas.save(R/'evolution-contact.jpg',quality=94)
(R/'morph-manifest.json').write_text(json.dumps(records,indent=2));print(records)
