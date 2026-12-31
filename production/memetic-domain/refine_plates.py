"""Second pass: dimensional floor material, organic slate strata and red crevices.
Use canonical art textures and independent noise to remove tiling, preserve
native collision. Original VOX fold sprites are staged in the void, never
tiled in a regular grid. Exterior terrain retained from existing painter.
"""
from pathlib import Path
import json
import numpy as np
from PIL import Image, ImageEnhance,ImageDraw,ImageFilter
from scipy.ndimage import gaussian_filter,distance_transform_edt,map_coordinates
R=Path(__file__).resolve().parents[2];A=R/'assets/world/dressing'
ref=json.loads((R/'data/reference.json').read_text());profiles=json.loads((R/'data/world-art-direction.json').read_text())
base=Image.open(A/'floor-archival.webp').convert('RGB')
fold=Image.open(A/'vox-fold-surface.png').convert('RGBA')
S=48
def noise(rng,h,w,step):
 a=rng.random((max(2,h//step+2),max(2,w//step+2)))
 return np.asarray(Image.fromarray((a*255).astype(np.uint8)).resize((w,h),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5
def sample_tex(rng,h,w):
 a=np.asarray(base,dtype=np.float32);H,W=a.shape[:2];Y,X=np.indices((h,w),dtype=np.float32)
 # Mirrored coordinates and subtle distortion remove obvious repeated crops.
 def tri(v,n):
  return np.minimum(v%(2*n-2),2*n-2-v%(2*n-2))
 x=tri(X*0.86+rng.integers(0,W)+noise(rng,h,w,103)*190,W)
 y=tri(Y*0.86+rng.integers(0,H)+noise(rng,h,w,143)*170,H)
 return np.stack([map_coordinates(a[:,:,c],[y,x],order=1) for c in range(3)],axis=-1)
keys=['relay_studio','relay_archive','relay_chamber','relay_assembly','relay06_threshold','relay_interior','relay_gorge']
for i,k in enumerate(keys):
 m=ref['maps'][k];w,h=m['width']*S,m['height']*S;rng=np.random.default_rng(83610+i);is_studio=k=='relay_studio'
 Y,X=np.indices((h,w),dtype=np.float32)
 mask=np.repeat(np.repeat(np.array(m['walk']).reshape(m['height'],m['width']).astype(bool),S,0),S,1)
 dist=distance_transform_edt(mask);outside=distance_transform_edt(~mask)
 n1=noise(rng,h,w,150);n2=noise(rng,h,w,42);n3=noise(rng,h,w,9)
 tex=sample_tex(rng,h,w)
 # Red-black fractures: a warped thin boundary, stressed strata, separate
 # muted crimson and dark physical crack details, no repeated decorative rings.
 seamfield=noise(rng,h,w,110)+noise(rng,h,w,26)*.29
 cracks=np.exp(-np.abs(seamfield-.025)*65)*np.clip(.4+n1*1.4,.1,1)
 if is_studio:
  surface=tex*.95+np.array([21,14,10],dtype=np.float32);void=tex*.27+np.array([9,6,5],dtype=np.float32)
  surface+=cracks[:,:,None]*np.array([9,4,1],dtype=np.float32)
 else:
  surface=tex*1.22+np.array([9,3,8],dtype=np.float32);void=tex*.29+np.array([13,5,11],dtype=np.float32)
  surface+=cracks[:,:,None]*np.array([34,-7,-5],dtype=np.float32)
  void+=np.maximum(0,n1+.13)[:,:,None]*np.array([37,7,13],dtype=np.float32)
 # broad localized illumination at real objects for contrast and orientation
 halo=np.zeros((h,w),np.float32)
 for pt in m['points']:
  px=(pt['x']+.5)*S;py=(pt['y']+.5)*S;halo+=np.exp(-((X-px)**2+(Y-py)**2)/(2*92**2))*.19
 tint=np.array([1.8,1.4,1.2] if is_studio else [1.4,.75,.68],dtype=np.float32)
 surface*=np.clip(1+n1*.38+n2*.22+n3*.10,.66,1.35)[:,:,None]
 surface+=halo[:,:,None]*[54,36,26] if is_studio else halo[:,:,None]*[29,13,19]
 # lip and raised vertical strata along actual edges. Irregular foam is
 # visual only; native floor positions remain exact.
 rough=(n2*5+n3*3)
 edge=np.exp(-np.maximum(0,dist+rough)/8)*mask
 outer=(outside<22+rough)&~mask
 rock=tex*.51+np.array([12,4,9],dtype=np.float32)
 rock*=np.clip(1+np.sin((Y/4+n2*2))*.09+n3*.16,.5,1.35)[:,:,None]
 crackline=np.exp(-np.abs(outside-5-rough*.55)/4)*~mask
 void+=crackline[:,:,None]*np.array([41,11,17],dtype=np.float32)
 rgb=np.where(mask[:,:,None],surface,void)
 rgb=np.where(outer[:,:,None],rock,rgb)
 rgb+=edge[:,:,None]*(np.array([42,26,19]) if is_studio else np.array([51,16,19]))
 rgb-=((dist<4)&mask)[:,:,None]*np.array([11,11,11])
 # grounded contact shadows for every obstacle, not floating objects
 for o in m['obstacles']:
  px=(o['x']+o['w']/2)*S;py=(o['y']+o['h'])*S;shadow=np.exp(-((X-px)/(max(35,o['w']*S*.50)))**2-((Y-py)/(max(18,o['h']*S*.25)))**2)
  rgb*=1-shadow[:,:,None]*.23
 # localized visual richness: large nonrepeating fractured slab groupings near
 # edges, but not a regular scatter of identical stamped rocks.
 im=Image.fromarray(np.clip(rgb,0,255).astype(np.uint8),'RGB').convert('RGBA')
 if not is_studio:
  coords=[]
  for _ in range(90):
   xx=int(rng.integers(80,max(81,w-80)));yy=int(rng.integers(70,max(71,h-80)))
   if outside[yy,xx]<85 or any((xx-a)**2+(yy-b)**2<260**2 for a,b in coords):continue
   if len(coords)>=9:break
   coords.append((xx,yy));a=fold.copy()
   if rng.random()<.5:a=a.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
   a=a.rotate(float(rng.uniform(-9,9)),resample=Image.Resampling.BICUBIC,expand=True)
   sz=int(rng.integers(150,280));a.thumbnail((sz,int(sz*.74)))
   alpha=a.getchannel('A').point(lambda v:int(v*.70));a.putalpha(alpha)
   im.alpha_composite(a,(xx-a.width//2,yy-a.height//2))
 im.convert('RGB').save(A/('floor-'+profiles[k]['floor']+'.webp'),quality=92,method=6)
print('7 dimensional floor plates refined from canonical materials')
