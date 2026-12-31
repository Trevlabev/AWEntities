"""Native 20-frame antenna and membrane morph; original source art only.
Hand-authored landmarks, continuous inverse mesh, signed-distance silhouette,
and a transient resonance material (no detached cross-faded faces).
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np,json,hashlib
from scipy.spatial import Delaunay
from scipy.ndimage import map_coordinates,distance_transform_edt
R=Path(__file__).resolve().parents[2];N=256;F=20
# correspondence: three antenna tips, canopy apex, central hinge, outer
# acoustic membrane edges, folded internal fan seams, facial aperture,
# ventral stem and two fin attachment/endpoint pairs.
first=[[82,38],[72,56],[163,70],[109,67],[131,107],[52,116],[52,145],[68,164],[193,116],[204,146],[188,162],[104,115],[137,136],[161,153],[138,171],[110,183],[114,219],[94,199],[87,220],[156,193],[161,211]]
last=[[131,30],[120,44],[164,54],[118,70],[146,106],[49,119],[20,156],[48,181],[206,119],[240,153],[211,180],[94,115],[136,128],[174,148],[149,162],[130,178],[130,194],[106,187],[69,215],[172,185],[193,215]]
fixed=[[0,0],[127,0],[255,0],[0,127],[255,127],[0,255],[127,255],[255,255],[0,64],[255,64],[0,192],[255,192]]
p0=np.array(first+fixed,float);p1=np.array(last+fixed,float)
Y,X=np.indices((N,N),dtype=np.float32);query=np.stack([X.ravel(),Y.ravel()],axis=1)
def mapped(im,p,q):
 tri=Delaunay(q);simplex=tri.find_simplex(query);idx=np.maximum(simplex,0);bary=np.einsum('nij,nj->ni',tri.transform[idx,:2],query-tri.transform[idx,2]);w=np.column_stack((bary,1-bary.sum(1)))
 coords=np.einsum('ni,nij->nj',w,p[tri.simplices[idx]]);mx=coords[:,0].reshape(N,N);my=coords[:,1].reshape(N,N)
 return np.stack([map_coordinates(im[:,:,i],[my,mx],order=1,mode='constant',cval=0) for i in range(4)],2)
def sdf(a):
 inside=a>110;return distance_transform_edt(inside)-distance_transform_edt(~inside)
def extended(im):
 inside=im[:,:,3]>110;nearest=distance_transform_edt(~inside,return_distances=False,return_indices=True)
 return im[nearest[0],nearest[1],:3]
def morph(a,b,v):
 if v<=0:return a.copy()
 if v>=1:return b.copy()
 e=v*v*(3-2*v);q=p0*(1-e)+p1*e
 q[:len(first),1]+=np.sin(np.arange(len(first))*1.47-v*np.pi*3)*np.sin(v*np.pi)*2
 wa=mapped(a,p0,q);wb=mapped(b,p1,q);d=(1-e)*sdf(wa[:,:,3])+e*sdf(wb[:,:,3])
 alpha=np.clip((d+.5)*190,0,255);dom=extended(wa if e<.5 else wb);lum=dom.mean(2)/255
 plasma=np.sin(np.pi*v)**1.8;energy=np.array([193,108,177]);color=dom*(1-.91*plasma)+(energy[None,None,:]*(.58+.52*lum[:,:,None])+np.array([17,15,24]))*.91*plasma
 # Acoustic bands sweep from the central aperture outward as the membranes unfold.
 radial=np.sqrt(((X-144)*.78)**2+(Y-164)**2)
 wave=(np.cos(radial*.29-v*22)>.94)*plasma*.43
 color=color*(1-wave[:,:,None])+np.minimum(255,energy+49)*wave[:,:,None]
 edge=np.exp(-np.maximum(d,0)/2.4)*plasma*.48;color=color*(1-edge[:,:,None])+np.minimum(255,energy+57)*edge[:,:,None]
 return np.dstack((np.clip(color,0,255),alpha)).astype('uint8')
paths=[R/'assets/sprites/AWE-099-front.png',R/'assets/sprites/AWE-100-front.png']
a,b=[np.array(Image.open(p).convert('RGBA').resize((256,256),Image.Resampling.LANCZOS)) for p in paths]
atlas=Image.new('RGBA',(1280,1024));sheet=Image.new('RGB',(1000,210),'#1b2226');frames=[]
for i in range(F):
 frame=Image.fromarray(morph(a,b,i/(F-1)),'RGBA');atlas.paste(frame,((i%5)*N,(i//5)*N));frames.append(frame)
 if i in [0,4,9,14,19]:
  j=[0,4,9,14,19].index(i);thumb=frame.resize((190,190),Image.Resampling.LANCZOS);sheet.paste(thumb,(j*200+5,0),thumb)
  ImageDraw.Draw(sheet).text((j*200+8,194),f'frame {i+1:02d}',fill='#e0e5e7')
path=R/'assets/sprites/manifestation/AWE-099-to-100.png';atlas.save(path,compress_level=6)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
out=R/'production/vox-family040/morph-manifest.json'
out.write_text(json.dumps({'from':'AWE-099','to':'AWE-100','path':str(path.relative_to(R)),'frames':F,'columns':5,'frameSize':N,'source_sha256':sha(paths[0]),'target_sha256':sha(paths[1]),'runtime_sha256':sha(path),'method':'hand-registered 21-landmark optical mesh, continuous silhouette, acoustic bands; exact LANCZOS endpoints'},indent=2)+'\n')
sheet.save(R.parent/'audit/vox-next/evolution-review.jpg',quality=93)
assert np.array_equal(np.array(frames[0]),a) and np.array_equal(np.array(frames[-1]),b)
print('20 frames, 1280x1024, actual downsampled endpoints preserved',path.stat().st_size,sha(path))
