"""AWEntities visual convergence: original layered surface and architecture pass.
Consumes exact authored maps; never changes map cells, collisions, encounters or portals.
Original atlases are stored in owner-only production archive, not runtime PCK."""
from pathlib import Path
from PIL import Image,ImageFilter,ImageDraw
import numpy as np
from scipy.ndimage import gaussian_filter,distance_transform_edt, binary_fill_holes
import hashlib,json,sys,math
ROOT=Path(__file__).resolve().parents[2]
SRC=Path(sys.argv[1]);OUT=ROOT/'assets/world/dressing'
D=json.loads((ROOT/'data/reference.json').read_text())['maps']; P=json.loads((ROOT/'data/world-art-direction.json').read_text())
S=72
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
material=Image.open(SRC/'material-atlas.png').convert('RGB'); architecture=Image.open(SRC/'architecture-atlas.png').convert('RGBA')
assert material.size==(1536,1024) and architecture.size==(1536,1024)
materials={}
for idx,name in enumerate(['walnut','carpet','terrazzo','concrete','slate','cobble']):
 x=idx%3*512;y=idx//3*512;materials[name]=material.crop((x+2,y+2,x+510,y+510))
modules={}
for idx,name in enumerate(['motel-wall','bureau-wall','dark-arcade','astral-terrace']):
 x=idx%2*768;y=idx//2*512;im=architecture.crop((x,y,x+768,y+512))
 ar=np.array(im);ar[:,:,3][ar[:,:,3]<5]=0;im=Image.fromarray(ar)
 im=im.crop(im.getchannel('A').getbbox());assert im.getchannel('A').getextrema()[1]>=245
 im.thumbnail((768,768),Image.Resampling.LANCZOS);p=OUT/('finish-'+name+'.png');im.save(p,optimize=True);modules[name]=im
furniture=Image.open(SRC/'furniture-atlas.png').convert('RGBA')
for name,box in zip(['bureau-desk','terminal-bank','waiting-bench','motel-sofa'],[(0,0,740,590),(740,0,1448,590),(0,590,740,1086),(740,590,1448,1086)]):
 im=furniture.crop(box);ar=np.array(im);ar[:,:,3][ar[:,:,3]<12]=0;im=Image.fromarray(ar)
 im=im.crop(im.getchannel('A').getbbox());im.thumbnail((640,640),Image.Resampling.LANCZOS)
 im.save(OUT/('finish-'+name+'.png'),optimize=True);modules[name]=im
dark=Image.open(SRC/'dark-atlas.png').convert('RGBA')
dw,dh=dark.size
for name,box in zip(['dark-lantern','dark-alley-door','dark-storefront','dark-station-entry'],[(0,0,dw//2,596),(dw//2,0,dw,596),(0,596,dw//2,dh),(dw//2,596,dw,dh)]):
 im=dark.crop(box);ar=np.array(im);ar[:,:,3][ar[:,:,3]<12]=0;im=Image.fromarray(ar)
 im=im.crop(im.getchannel('A').getbbox());im.thumbnail((640,640),Image.Resampling.LANCZOS)
 im.save(OUT/('finish-'+name+'.png'),optimize=True);modules[name]=im
# Preserve source door and partition silhouette, improve only the physical surface.
for path in sorted(OUT.glob('*.png')):
 if not path.name.startswith(('partition-','cutaway-','recessed-','threshold-')) or 'bureau' not in path.name and 'motel' not in path.name:continue
 im=Image.open(path).convert('RGBA');a=np.asarray(im,dtype=np.float32).copy();hh,ww=a.shape[:2]
 tex=np.array(materials['walnut' if 'motel' in path.name else 'concrete'].resize((ww,hh),Image.Resampling.LANCZOS),dtype=np.float32)
 relief=tex.mean(axis=2);relief=(relief-relief.mean())/max(1.,relief.std())
 a[:,:,:3]=np.clip(a[:,:,:3]*(1+np.clip(relief,-2,2)[:,:,None]*.115),0,255)
 name=path.stem;im=Image.fromarray(a.astype(np.uint8));im.save(OUT/('finish-'+name+'.png'),optimize=True);modules[name]=im
for key,mat in [('motel-border','walnut'),('bureau-border','concrete')]:
 im=materials[mat].resize((216,216),Image.Resampling.LANCZOS)
 ar=np.asarray(im,dtype=np.float32)*(.63 if mat=='walnut' else .57)
 im=Image.fromarray(np.clip(ar,0,255).astype(np.uint8)).convert('RGBA')
 im.save(OUT/('finish-'+key+'.png'),optimize=True);modules[key]=im
def tile_mat(key,w,h,seed,scale):
 rng=np.random.default_rng(seed)
 t=materials[key].resize((scale,scale),Image.Resampling.LANCZOS)
 a=np.array(t,dtype=np.float32)
 # Mirror-tile with deterministic initial offset; original source remains intact.
 a=np.concatenate((a,a[:,::-1]),axis=1);a=np.concatenate((a,a[::-1]),axis=0)
 yy=(np.arange(h)+rng.integers(0,2*scale))%(scale*2);xx=(np.arange(w)+rng.integers(0,2*scale))%(scale*2)
 return a[yy[:,None],xx[None,:]]
def ell(g,x,y,sx,sy):
 yy,xx=g
 return np.exp(-.5*((xx-x)**2/(sx*sx)+(yy-y)**2/(sy*sy)))
def paint_material(old,key,w,h,seed,detail=.65,scale=480):
 t=tile_mat(key,w,h,seed,scale);mean=t.mean(axis=(0,1))
 # Lift material to original illumination/color family while retaining all
 # original inlay, route paint and semantic floor seams. High-frequency relief
 # from actual authored atlas, not generic random noise.
 lumold=old.mean(axis=2);lum=gaussian_filter(lumold,18)
 src_lum=mean.mean()
 gain=np.clip(lum/(src_lum+1),.62,1.62)
 tinted=t*gain[:,:,None]
 blend=old*(1-detail)+tinted*detail
 # Preserve edges and inlays already explicit in the original authored plate.
 edge=np.abs(lumold-gaussian_filter(lumold,3.2))
 protect=np.clip(edge/20,0,.74)
 blend=blend*(1-protect[:,:,None])+old*protect[:,:,None]
 return blend
def atlas_base(key):
 if key in ('motel','hall','office'):return 'interior-'+key+'.webp'
 if key in ('guest04','guest08','guest12'):return 'chapter-'+key+'.webp'
 if key=='thirteen-tension':return 'chapter-thirteen-tension.webp'
 if key=='thirteen-settled':return 'chapter-thirteen-settled.webp'
 if key in ('reception','orientation','lab','operations','service','relay','reservoir','archive','annex'):return 'interior-'+key+'.webp'
 return 'floor-'+str(P[key]['floor'])+'.webp'
INTERIORS=['motel','hall','office','guest04','guest08','guest12','thirteen-tension','thirteen-settled','reception','orientation','lab','operations','service','relay','reservoir','archive','annex']
ASTRAL=[k for k in D if k.startswith('astral')]
DARK=[k for k in D if k.startswith('dark_')]
TARGETS=INTERIORS+ASTRAL+DARK+["expedition"]
only=set(sys.argv[2:])
rows=[] if not only else [r for r in json.loads((ROOT/'data/environment-finish-manifest.json').read_text())['maps'] if r['variant'] not in only]
for idx,key in enumerate(TARGETS):
 if only and key not in only:continue
 actual='thirteen' if key.startswith('thirteen-') else key;m=D[actual]
 w=m['width']*S;h=m['height']*S
 old=Image.open(OUT/atlas_base(key)).convert('RGB').resize((w,h),Image.Resampling.LANCZOS)
 base=np.asarray(old,dtype=np.float32)
 walk=np.repeat(np.repeat(np.array(m['walk']).reshape(m['height'],m['width']),S,axis=0),S,axis=1).astype(bool)
 yy,xx=np.mgrid[:h,:w].astype(np.float32);g=(yy,xx)
 is_motel=actual in ['motel','hall','office','guest04','guest08','guest12','thirteen'];is_astral=actual.startswith('astral');is_dark=actual.startswith('dark_')
 seed=4300+idx
 if is_motel:
  out=paint_material(base,'walnut',w,h,seed,.72,275)*np.array([.84,.87,.91])
  r,gc,b=base[:,:,0],base[:,:,1],base[:,:,2]
  rug_mask=np.clip((r-gc*1.32-6)/26,0,1)*np.clip((r-b*1.17)/23,0,1)
  carpet=paint_material(base,'carpet',w,h,seed+26,.76,306)
  out=out*(1-rug_mask[:,:,None])+carpet*rug_mask[:,:,None]
  if actual=='thirteen':
   # The tension plate's purple anomalous surface is mechanically meaningful;
   # do not paint it with ordinary timber or erase the established transition.
   anomaly=np.clip((b-r*.9+8)/30,0,.9)
   mineral=paint_material(base,'slate',w,h,seed+49,.60,480)
   out=out*(1-anomaly[:,:,None])+mineral*anomaly[:,:,None]
 elif is_astral:
  mineral=paint_material(base,'slate',w,h,seed,.68,255)
  # Fill only the original stone silhouette; the bright void remains pale.
  luminance=base.mean(axis=2)
  mineralmask=np.maximum(walk.astype(float),np.clip((138-luminance)/90,0,.86))
  out=base*(1-mineralmask[:,:,None])+mineral*mineralmask[:,:,None]
 elif is_dark:
  t='cobble' if actual in ['dark_street','dark_underpass','dark_platform'] else 'concrete'
  mixed=paint_material(base,t,w,h,seed,.72 if t=='cobble' else .68,235)
  # Preserve the dark void, railway bed, thresholds and corridor cutaway.
  lum=base.mean(axis=2);mask=np.maximum(walk.astype(float),np.clip((lum-20)/40,0,.8))
  out=base*(1-mask[:,:,None])+mixed*mask[:,:,None]
  if actual=='dark_street':
   # Asphalt carriageway and stone pavements are visibly different materials.
   asphalt=paint_material(base,'concrete',w,h,seed+8,.53,105)*np.array([.65,.72,.80])
   pavement=((xx<7*S)|(xx>27*S))&walk
   carriage=walk&~pavement
   out[carriage]=asphalt[carriage]*.68+base[carriage]*.32
   out[pavement]*=np.array([.86,.87,.86])
   for bx in [7*S,27*S]:
    rim=np.exp(-((xx-bx)/(S*.03))**2)*walk
    out+=rim[:,:,None]*np.array([22,21,17])
 else:
  t='concrete' if actual in ['lab','service','relay','reservoir','annex'] else 'terrazzo'
  out=paint_material(base,t,w,h,seed,.76,200)*np.array([.72,.76,.79])
 # Ambient contact shade, grounded in actual old object footprints. Never
 # create an artificial collision on the walkable floor.
 shadow=np.zeros((h,w),np.float32)
 for o in m['obstacles']:
  x=(o['x']+o['w']/2)*S;y=(o['y']+o['h'])*S
  shadow+=ell((yy,xx),x+S*.15,y+S*.12,max(S*.36,o['w']*S*.43),max(S*.23,o['h']*S*.24))*.25
 for p in m['points']:
  # Characters/creatures move, so they cannot leave permanent baked shadows.
  a=p.get('asset','')
  if a.startswith('AWE-') or p.get('kind') in ['npc','wild','trainer'] or a.startswith('map-') and a not in ['map-console','map-files','map-pod','map-threshold','map-phone']:continue
  x=(p['x']+.50)*S;y=(p['y']+.88)*S
  shadow+=ell((yy,xx),x+S*.10,y+S*.09,S*.40,S*.20)*.20
 # Physical contact boundary: softly darkened at walls/edges, not flat border.
 dist=distance_transform_edt(walk)
 if not is_astral:
  shadow+=np.exp(-dist/(S*.28))*walk*.17
 out*=np.clip(1-shadow[:,:,None],.50,1)
 # Layered warm practical pools and a cool environment fill. Light positions
 # are from canonical authored visual profiles, not new gameplay information.
 lights=P[actual].get('lights',[])
 glow=np.zeros((h,w),np.float32)
 for lx,ly in lights:
  x=(lx+.5)*S;y=(ly+.53)*S
  amount=.21 if is_motel else .25 if is_dark else .14
  if is_astral:amount=.12
  glow+=ell((yy,xx),x,y,S*(2.65 if is_dark else 2.0),S*1.65)*amount
 if is_motel:
  for x in np.linspace(S*2,w-S*2,4):
   glow+=ell((yy,xx),x,S*1.9,S*1.9,S*1.7)*.24
  out=out*(1+np.minimum(glow,.44)[:,:,None]*np.array([1.0,.61,.25]))+np.minimum(glow,.5)[:,:,None]*np.array([12,6,2])
 elif is_dark:
  out=out*(1+np.minimum(glow,.42)[:,:,None]*np.array([1.05,.58,.22]))+np.minimum(glow,.4)[:,:,None]*np.array([17,7,1])
  # Irregular amber highlights reflect on actual walkable wet stone seams.
  if actual in ['dark_street','dark_underpass','dark_platform']:
   reflection=np.zeros((h,w),np.float32)
   rng=np.random.default_rng(seed+91)
   for lx,ly in lights:
    for j in range(30):
     x=(lx+.5)*S+rng.uniform(-S*.8,S*.8);y=(ly+.5)*S+rng.uniform(-S*.5,S*1.7)
     reflection+=ell((yy,xx),x,y,S*.23+rng.uniform(0,S*.14),S*.019+rng.uniform(0,S*.02))*rng.uniform(.35,1)
   out+=np.minimum(reflection,.85)[:,:,None]*walk[:,:,None]*np.array([24,13,4])
 elif is_astral:
  out+=np.minimum(glow,.2)[:,:,None]*walk[:,:,None]*np.array([20,16,8])
 else:
  for x in np.linspace(S*2,w-S*2,4): glow+=ell((yy,xx),x,S*2.1,S*1.9,S*1.5)*.15
  out=out*(1+np.minimum(glow,.42)[:,:,None]*np.array([.84,.75,.56]))
 # Wide composition and lighting separation, as successful forest scene.
 vignette=1-.09*((xx/w-.5)**2+(yy/h-.5)**2)*2
 if not is_astral:out*=vignette[:,:,None]
 result=Image.fromarray(np.clip(out,0,255).astype(np.uint8),'RGB')
 # Baked distant architecture only within void. The exact path never is
 # covered; no scenic shape can look like a newly available bridge.
 if is_astral:
  rgba=Image.new('RGBA',(w,h));sprite=modules['astral-terrace']
  placements=[(2.4,3.2,4.6),(m['width']-2.5,5.3,4.4),(2.5,m['height']-3.1,3.8),(m['width']-2.3,m['height']-3.9,4.0)]
  # Layer remote floating masonry into actual void pockets close to the path.
  from scipy.ndimage import maximum_filter
  cells=np.array(m['walk']).reshape(m['height'],m['width']).astype(bool)
  gap=distance_transform_edt(~cells)
  candidates=np.argwhere((gap==maximum_filter(gap,size=5))&(gap>=2)&(gap<=5.5))
  picked=[]
  for cy,cx in sorted(candidates,key=lambda q:(abs(q[0]-m['height']/2)+abs(q[1]-m['width']/2))):
   if cy<4 or cy>m['height']-4 or cx<4 or cx>m['width']-4:continue
   if any(abs(cx-x)+abs(cy-y)<6 for x,y in picked):continue
   picked.append((cx,cy))
   placements.append((cx+.5,cy+.5,3.4))
   if len(picked)>=4:break
  for j,(x,y,width) in enumerate(placements):
   variants=[modules['astral-terrace'],Image.open(OUT/'astral-fractured-terraces.png').convert('RGBA'),Image.open(OUT/'astral-suspended-stack.png').convert('RGBA'),Image.open(OUT/'astral-folded-structure.png').convert('RGBA')]
   source=variants[j%len(variants)]
   sz=(int(width*S),int(width*S*source.height/source.width));f=source.resize(sz,Image.Resampling.LANCZOS)
   if j%2:f=f.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
   a=f.getchannel('A').point(lambda a:int(a*(.69 if j<2 else .82 if j<4 else .38)))
   f.putalpha(a)
   rgba.alpha_composite(f,(round(x*S-sz[0]/2),round(y*S-sz[1])))
  ar=np.array(rgba);ar[:,:,3][walk]=0
  result=Image.alpha_composite(result.convert('RGBA'),Image.fromarray(ar)).convert('RGB')
  # The mineral slabs have real visual height. Extrude the existing platform
  # silhouette downward *only into the authored pale void*, preserving every
  # walk cell and the visible gold rim. Textured sides recede into haze.
  geometry=(base.mean(axis=2)<110)|walk
  void=(base.mean(axis=2)>135)&~walk
  ar=np.asarray(result,dtype=np.float32).copy()
  depth=round(S*.62)
  ext=np.zeros((h,w),dtype=np.float32)
  for j in range(depth,0,-1):
   layer=np.zeros((h,w),bool);layer[j:]=geometry[:-j]
   ext[(layer&void)]=j
  face=(ext>0)&void
  stone=tile_mat('slate',w,h,seed+101,190)*np.array([.67,.67,.70])
  fade=(ext/max(1,depth))[:,:,None]
  stone=stone*(1-fade*.31)+fade*np.array([38,40,41])
  # narrow bevel rim and fine vertical fracture seams.
  edge=(ext<=4)&face
  stone[edge]*=1.28
  alpha=np.clip(1-fade*.17,.0,1.)
  ar[face]=ar[face]*(1-alpha[face])+stone[face]*alpha[face]
  drop=gaussian_filter(face.astype(np.float32),S*.16)*.22*void*(~face)
  ar*=1-drop[:,:,None]
  result=Image.fromarray(np.clip(ar,0,255).astype(np.uint8),'RGB')
 dest=OUT/('finish-'+key.replace('_','-')+'.webp');result.save(dest,quality=92,method=5)
 rows.append({'map':actual,'variant':key,'asset':str(dest.relative_to(ROOT)),'sha256':sha(dest),'size':list(result.size),'source_plate':atlas_base(key),'walkSha256':hashlib.sha256(json.dumps(m['walk'],separators=(',',':')).encode()).hexdigest()})
 print(key,result.size,flush=True)
manifest={'schema':1,'visual_identity':'Unified painterly 2.5D; actual playable outdoor road benchmark, distinct regional palettes, original material sources and directional contact shadows','masters':{'material':sha(SRC/'material-atlas.png'),'architecture':sha(SRC/'architecture-atlas.png'),'furniture':sha(SRC/'furniture-atlas.png'),'street':sha(SRC/'dark-atlas.png')},'maps':rows,'modules':[{'asset':str((OUT/('finish-'+k+'.png')).relative_to(ROOT)),'sha256':sha(OUT/('finish-'+k+'.png'))} for k in modules],'authority':'Presentation only; exact canonical walk, doors, points and collision remain unchanged.'}
(ROOT/'data/environment-finish-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
