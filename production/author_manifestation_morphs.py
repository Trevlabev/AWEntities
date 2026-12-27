"""Original anatomical manifestation transitions, from the exact approved runtime sprites.
Family-specific hand-placed anchors correspond to the major mask/shell/facet
anatomy and appendages. Each inbetween uses an inverse piecewise-affine mesh
and signed-distance silhouette interpolation; no pixel-space opacity crossfade.
All endpoint art remains exact. The generated atlases are runtime derivatives.
"""
from pathlib import Path
import hashlib,json
import numpy as np
from PIL import Image,ImageDraw
from scipy.spatial import Delaunay
from scipy.ndimage import map_coordinates,distance_transform_edt
R=Path(__file__).resolve().parents[1];O=R/'assets/sprites/manifestation';O.mkdir(exist_ok=True)
N=256;FRAMES=20;COLS=5
# These correspondences are authored in the common 256px sprite canvas.
# Identity/masks, shell growth, crystalline folding respectively. Endpoints
# deliberately include attaching secondary features, not a random grid morph.
anchors={
 1:[[78,32],[119,35],[111,75],[107,110],[74,128],[141,113],[170,130],[47,157],[200,161],[112,168],[164,184],[181,207],[138,219],[91,208],[127,233]],
 2:[[101,54],[139,51],[127,83],[125,116],[69,108],[186,108],[175,143],[25,166],[230,156],[126,171],[170,192],[193,201],[128,229],[74,205],[128,241]],
 3:[[85,25],[160,24],[126,72],[126,105],[65,91],[200,93],[179,139],[23,161],[233,160],[127,166],[172,193],[201,204],[127,219],[75,218],[128,239]],
 4:[[76,77],[128,79],[94,115],[92,143],[52,124],[129,132],[146,168],[30,184],[217,183],[117,183],[149,202],[205,220],[131,235],[69,223],[129,244]],
 5:[[107,32],[154,46],[123,74],[107,113],[57,109],[167,107],[145,158],[40,180],[218,178],[129,164],[156,194],[209,220],[130,235],[75,220],[129,244]],
 6:[[76,31],[157,26],[103,70],[104,107],[35,94],[187,85],[157,142],[16,185],[239,184],[130,160],[155,188],[224,218],[135,234],[64,219],[129,244]],
 7:[[134,22],[171,53],[127,75],[125,108],[62,123],[192,120],[142,145],[30,164],[227,170],[124,167],[161,184],[190,221],[136,228],[75,221],[127,244]],
 8:[[120,32],[157,45],[115,69],[125,105],[65,104],[195,104],[147,145],[18,153],[239,156],[126,173],[159,187],[216,219],[139,234],[65,225],[127,244]],
 9:[[93,76],[153,72],[125,103],[129,126],[48,132],[194,118],[147,159],[16,175],[239,176],[123,182],[161,196],[226,229],[139,233],[52,228],[127,244]]
}
fixed=[[0,0],[127,0],[255,0],[0,127],[255,127],[0,255],[127,255],[255,255],[0,64],[255,64],[0,192],[255,192]]
Y,X=np.indices((N,N),dtype=np.float32);query=np.stack([X.ravel(),Y.ravel()],axis=1)
def mapped(img,p0,p1,q,frac):
 t=Delaunay(q);simplex=t.find_simplex(query); good=simplex>=0;idx=np.maximum(simplex,0);bary=np.einsum('nij,nj->ni',t.transform[idx,:2],query-t.transform[idx,2]);w=np.column_stack((bary,1-bary.sum(1)));points=np.einsum('ni,nij->nj',w,p0[t.simplices[idx]]);mx=points[:,0].reshape(N,N);my=points[:,1].reshape(N,N);channels=[map_coordinates(img[:,:,i],[my,mx],order=1,mode='constant',cval=0) for i in range(4)];return np.stack(channels,2)
def sdf(a):
 inside=a>110;return distance_transform_edt(inside)-distance_transform_edt(~inside)
def extended_rgb(im):
 inside=im[:,:,3]>110
 nearest=distance_transform_edt(~inside,return_distances=False,return_indices=True)
 return im[nearest[0],nearest[1],:3]
def morph(a,b,p0,p1,v,family):
 if v<=0:return a.copy()
 if v>=1:return b.copy()
 # Distinct tempo curves, while the mesh geometry follows actual landmarks.
 ease=v*v*(3-2*v)
 q=(1-ease)*p0+ease*p1
 if family==0:
  # Masks propagate in a subtly asynchronous arc; new faces grow from the
  # attachment landmarks instead of appearing as detached copies.
  q[:15,0]+=np.sin(np.arange(15)*1.9+v*np.pi*2)*np.sin(v*np.pi)*2.8
 elif family==1:
  # Shell landmarks expand around their common hinge before settling.
  center=np.array([126,126]);q[:15]+=((q[:15]-center)*np.sin(v*np.pi)*.036)
 else:
  # Wing/facet endpoints move in a wider angular fold; stable central pivot.
  for i in [0,1,7,8,11,13]:
   vec=q[i]-np.array([128,142]);q[i]+=np.array([-vec[1],vec[0]])*np.sin(v*np.pi)*(.04 if i%2 else -.055)
 wa=mapped(a,p0,p1,q,ease);wb=mapped(b,p1,p0,q,ease)
 dist=(1-ease)*sdf(wa[:,:,3])+ease*sdf(wb[:,:,3]);alpha=np.clip((dist+.5)*190,0,255)
 # Use the dominant live surface instead of two ghosted faces. The
 # phenomenon becomes a luminous intermediate material while the mesh and
 # actual changing alpha silhouette remain continuously visible.
 dominant=extended_rgb(wa if ease<.5 else wb)
 lum=np.mean(dominant,axis=2)/255.0
 energy=np.array([(214,128,117),(212,176,94),(163,134,237)][family],dtype=float)
 plasma=np.sin(np.pi*v)**1.7
 color=dominant*(1-plasma*.93)+(energy[None,None,:]*(.56+.64*lum[:,:,None])+np.array([15,22,27]))*plasma*.93
 edge=np.exp(-np.maximum(dist,0)/2.2)*plasma
 color=color*(1-edge[:,:,None]*.66)+np.minimum(255,energy+48)[None,None,:]*edge[:,:,None]*.66
 if family==0:
  pattern=(np.sin(Y*.22+v*15+np.sin(X*.07)*1.2)>.92)*plasma*.38
 elif family==1:
  radius=np.sqrt((X-120)**2+(Y-120)**2);pattern=(np.cos(radius*.35-v*12)>.92)*plasma*.44
 else:
  pattern=(np.sin((X+Y*.85)*.31+v*16)>.95)*plasma*.42
 color=color*(1-pattern[:,:,None])+np.minimum(255,energy+35)[None,None,:]*pattern[:,:,None]
 frame=np.zeros((N,N,4),dtype=np.uint8);frame[:,:,:3]=np.clip(color,0,255);frame[:,:,3]=alpha.astype('uint8');return frame
records=[]; sheet=Image.new('RGB',(640,6*112),'#142025');d=ImageDraw.Draw(sheet)
for row,(f,t) in enumerate([(1,2),(2,3),(4,5),(5,6),(7,8),(8,9)]):
 p0=np.array(anchors[f]+fixed,dtype=np.float64);p1=np.array(anchors[t]+fixed,dtype=np.float64)
 ap=R/'assets/sprites'/f'AWE-{f:03d}-front.png';bp=R/'assets/sprites'/f'AWE-{t:03d}-front.png';a=np.array(Image.open(ap).convert('RGBA'));b=np.array(Image.open(bp).convert('RGBA'))
 atlas=Image.new('RGBA',(N*COLS,N*((FRAMES+COLS-1)//COLS)))
 for i in range(FRAMES):
  frame=Image.fromarray(morph(a,b,p0,p1,i/(FRAMES-1),(f-1)//3),'RGBA');atlas.paste(frame,((i%COLS)*N,(i//COLS)*N))
  if i in [0,4,9,14,19]:
   v=frame.copy();v.thumbnail((120,94));j=[0,4,9,14,19].index(i);sheet.paste(v,(j*128+(128-v.width)//2,row*112+4),v)
 name=f'AWE-{f:03d}-to-{t:03d}.png';path=O/name;atlas.save(path,'PNG',compress_level=6);d.text((4,row*112+98),f'{f:03d} -> {t:03d} | authored mesh / silhouette',fill='white')
 # Lossless exported endpoint pixels must match the source, not just in thumbnail.
 re=Image.open(path).convert('RGBA');assert np.array_equal(np.array(re.crop((0,0,N,N))),a);last=FRAMES-1;assert np.array_equal(np.array(re.crop(((last%COLS)*N,(last//COLS)*N,(last%COLS+1)*N,(last//COLS+1)*N))),b)
 records.append({'from':f'AWE-{f:03d}','to':f'AWE-{t:03d}','path':str(path.relative_to(R)),'frames':FRAMES,'columns':COLS,'frameSize':N,'source':hashlib.sha256(ap.read_bytes()).hexdigest(),'target':hashlib.sha256(bp.read_bytes()).hexdigest(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'method':'authored landmarks, piecewise affine mesh, interpolated signed-distance silhouette, exact original endpoints'})
 print(name,path.stat().st_size,flush=True)
(R/'data/manifestation-morph-manifest.json').write_text(json.dumps(records,indent=2)+'\n');sheet.save(R.parent/'manifestation-morph-contact.jpg',quality=88)
