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
 if style=='Temporal':
  # Returning echo fronts fold back across the trailing silhouette.
  phase=ux*10+uy*7
  front=.46+.48*uy+.16*np.sin(phase)+.08*np.sin(angle*4)
  dx=7*q*np.sin(phase+u*math.tau);dy=5*q*np.cos(phase*1.2-u*math.tau)
  col=np.array((165,210,240),dtype=np.float32)/255
 else:
  # Mutually incompatible sections exchange alignment along a fractured seam.
  fold=np.where(ux+uy*.48>0,1,-1)
  front=.45+.32*ux+.18*fold*np.sin(uy*8)+.12*np.abs(uy)
  dx=11*q*fold*np.cos(uy*7+u*3);dy=7*q*fold*np.sin(ux*9-u*3)
  col=np.array((232,128,155),dtype=np.float32)/255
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
canvas=Image.new('RGB',(1024,840),'#18232b');draw=ImageDraw.Draw(canvas);records=[]
for row,(f,to,sty) in enumerate([('AWE-049','AWE-050','Temporal'),('AWE-050','AWE-051','Temporal'),('AWE-055','AWE-056','Paradox'),('AWE-056','AWE-057','Paradox')]):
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
