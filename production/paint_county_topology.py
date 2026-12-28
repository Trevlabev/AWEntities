"""Paint the two reauthored native maps using GreenKappa's original surface atlas.
Geometry from reference.json is authoritative; paths and river avoid false routes.
"""
from pathlib import Path
import json,hashlib,random,collections,math
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import distance_transform_edt,gaussian_filter,map_coordinates
root=Path(__file__).resolve().parents[1];assets=root/'assets/world/dressing'
maps=json.loads((root/'data/reference.json').read_text())['maps'];coords=json.loads((root/'data/tiles.json').read_text());atlas=Image.open(root/'assets/terrain_atlas.png').convert('RGB')
T=48
def tile_field(kind,w,h,rng):
 arr=np.zeros((h,w,3),np.float32)
 for y in range(h//T):
  for x in range(w//T):
   a,b=coords[f'tile-{kind}-{rng.integers(0,4)}'];arr[y*T:y*T+T,x*T:x*T+T]=np.asarray(atlas.crop((a*T,b*T,(a+1)*T,(b+1)*T)))
 return arr
def noise(w,h,n,rng):
 a=rng.random((max(2,h//n+2),max(2,w//n+2)))
 return np.array(Image.fromarray(np.uint8(a*255)).resize((w,h),Image.Resampling.BICUBIC),dtype=np.float32)/255
def grow(mask,amount):
 return np.clip((amount-distance_transform_edt(~mask))/max(1,amount),0,1)
def mask_image(m):return np.repeat(np.repeat(np.array(m).astype(bool),T,0),T,1)
def center(p):return ((p[0]+.5)*T,(p[1]+.5)*T)
def route(m,start,end):
 W,H=m['width'],m['height'];walk=lambda t:0<=t[0]<W and 0<=t[1]<H and m['walk'][t[1]*W+t[0]]
 start=tuple(start);end=tuple(end)
 def nearest(p):return min([(x,y) for y in range(H) for x in range(W) if walk((x,y))],key=lambda q:abs(q[0]-p[0])+abs(q[1]-p[1]))
 start=nearest(start);end=nearest(end);prev={start:None};q=collections.deque([start])
 while q:
  a=q.popleft()
  if a==end:break
  for n in [(a[0]+1,a[1]),(a[0],a[1]-1),(a[0]-1,a[1]),(a[0],a[1]+1)]:
   if walk(n) and n not in prev:prev[n]=a;q.append(n)
 if end not in prev:return []
 ans=[end]
 while prev[ans[-1]] is not None:ans.append(prev[ans[-1]])
 return ans[::-1]
def draw_map(id,seed):
 m=maps[id];W,H=m['width'],m['height'];w,h=W*T,H*T;rng=np.random.default_rng(seed);rr=random.Random(seed)
 walk=mask_image(np.array(m['walk']).reshape(H,W));kinds=np.array([x.split('-')[1] for x in m['tiles']]).reshape(H,W)
 water=mask_image(kinds=='water');wood=mask_image(kinds=='wood')
 broad=noise(w,h,130,rng);mid=noise(w,h,40,rng);fine=noise(w,h,9,rng)
 foliage=tile_field('pine',w,h,rng)*np.array([.89,1.08,.99]);grass=tile_field('grass',w,h,rng)*np.array([.96,1.05,.90]);gravel=tile_field('gravel',w,h,rng)*np.array([.93,.98,.90]);asphalt=tile_field('asphalt',w,h,rng)*np.array([.86,1.00,1.07])
 # Deep woodland carpet gradually emerges under walkable edges; no hard square checkerboard.
 yy,xx=np.indices((h,w),dtype=np.float32);warp=map_coordinates(gaussian_filter(walk.astype(float),9),[np.clip(yy+(mid-.5)*21,0,h-1),np.clip(xx+(broad-.5)*23,0,w-1)],order=1)
 rgb=foliage*(1-warp[:,:,None]*.74)+grass*(warp[:,:,None]*.74)
 # Ground path built from actual route cell centerlines.
 layers={}
 for spec in m['countyLayout']['paths']:
  k=spec['kind'];im=layers.setdefault(k,Image.new('L',(w,h)));dr=ImageDraw.Draw(im)
  pts=[]
  for a,b in zip(spec['points'],spec['points'][1:]):
   seg=route(m,a,b)
   if not seg:continue
   pts+=seg if not pts else seg[1:]
  if not pts:continue
  width=int(T*(2.18 if k=="road" else spec["width"]));p=[center(q) for q in pts]
  dr.line(p,fill=255,width=width,joint='curve')
  for x,y in p:dr.ellipse((x-width/2,y-width/2,x+width/2,y+width/2),fill=255)
 for kind,mask in sorted(layers.items(),key=lambda kv:kv[0]=="road"):
  a=np.array(mask.filter(ImageFilter.GaussianBlur(2.3 if kind=="road" else 5)),dtype=np.float32)/255; a=map_coordinates(a,[np.clip(yy+(mid-.5)*(6 if kind=="road" else 20),0,h-1),np.clip(xx+(broad-.5)*(6 if kind=="road" else 17),0,w-1)],order=1)
  a*=np.clip(gaussian_filter(walk.astype(np.float32),4)*1.5,0,1);a*=1-water
  a=np.clip(a*(1.05 if kind=="road" else .91+.11*mid),0,1)
  tex=asphalt if kind=='road' else gravel
  rgb=rgb*(1-a[:,:,None])+tex*a[:,:,None]
 # River and timber deck (actual existing west crossing, no visual shortcut).
 river=tile_field('water',w,h,rng)*np.array([.85,1.07,1.1]);deck=tile_field('wood',w,h,rng)
 rgb[water]=river[water];rgb[wood]=deck[wood]
 if id=='road':
  distance=distance_transform_edt(water)
  edge=(np.exp(-distance/8)*water)[:,:,None];rgb=rgb*(1-edge*.52)+np.array([72,113,104])*edge*.52
 # Cohesive lighting and color, avoid excessive dark mud flatness.
 rgb*=np.clip(.96+(broad-.5)*.38+(mid-.5)*.16+(fine-.5)*.10,.66,1.24)[:,:,None]
 shade=np.zeros((h,w),np.float32)
 for o in m['obstacles']:
  if o['asset']!='fir':continue
  cx=(o['x']+o['w']*.5)*T;cy=(o['y']+o['h']*.85)*T
  shade=np.maximum(shade,np.exp(-((xx-cx)/(T*max(.8,o['w']*.65)))**2-((yy-cy)/(T*.75))**2)*.24)
 rgb*=1-shade[:,:,None]
 im=Image.fromarray(np.uint8(np.clip(rgb,0,255))).convert('RGBA');over=Image.new('RGBA',im.size);dr=ImageDraw.Draw(over)
 # Faded county stripe follows paved center only. No striping on paths or entrances.
 if id=='road':
  for y in (5.53,7.48):
   dr.line((int(1.15*T),int(y*T),int(18.65*T),int(y*T)),fill=(156,168,160,107),width=2)
  for x in range(1,19,2):
   y=6.5*T;dr.line((int((x+.55)*T),int(y),int((x+1.45)*T),int(y)),fill=(202,160,91,165),width=3)
  # Metered parking on the actual forecourt. Building porch aligns to door at (22,4).
  dr.polygon([(19.4*T,4.8*T),(25.8*T,4.8*T),(26.6*T,6.6*T),(19.4*T,6.6*T)],fill=(35,43,41,105))
  for x in [20.0,21.1,23.8,24.9,26.0]:
   dr.line((int(x*T),int(5.1*T),int((x+.35)*T),int(5.8*T)),fill=(174,166,134,135),width=2)
  dr.rectangle((21.9*T,4.4*T,23.1*T,5.05*T),fill=(102,99,83,115))
  for x in range(8):
   a=(22.06+x*.116)*T;dr.line((int(a),int(4.85*T),int(a),int(5.02*T)),fill=(204,190,150,150),width=2)
  # Deposited riverbank pebbles and irregular current glints.
  for y0,sign in [(13*T,-1),(16*T,1)]:
   for i in range(300):
    x=rr.randrange(w);y=y0+sign*rr.randrange(0,18)
    if 11*T<x<14*T or 25*T-12<x<26*T+12:continue
    dr.ellipse((x,y,x+rr.randint(3,12),y+rr.randint(1,5)),fill=(109,121,103,rr.randint(30,125)))
 else:
  # Small gravel pads around actual workshop and survey equipment; no fake paths.
  for x,y,r in [(5,5,42),(21,13,49),(24,15,33)]:
   cx,cy=center((x,y));dr.ellipse((cx-r,cy-r*.7,cx+r,cy+r*.7),fill=(159,139,92,45))
 # Ground-level signs of occupation: fallen needles, damp tire tracks, moss spots.
 for _ in range(1800):
  x=rr.randrange(w);y=rr.randrange(h)
  if water[y,x] or wood[y,x]:continue
  if walk[y,x] and rr.random()<.7:continue
  c=(124,101,65,rr.randrange(20,90)) if rr.random()<.62 else (74,112,62,rr.randrange(15,70))
  dr.line((x,y,x+rr.randrange(2,9),y+rr.randrange(-3,4)),fill=c,width=1)
 im=Image.alpha_composite(im,over)
 arr=np.asarray(im.convert('RGB'),dtype=np.float32)
 for x,y,r,colour in ([(22,4,95,(23,15,2)),(6,5,65,(15,9,0)),(27,6,65,(12,10,1))] if id=='road' else [(5,5,70,(16,8,1)),(21,12,95,(24,12,0)),(24,15,55,(10,8,1))]):
  cx,cy=center((x,y));glow=np.exp(-((xx-cx)**2+(yy-cy)**2)/r**2);arr+=glow[:,:,None]*np.array(colour)
 out=assets/('county-layout-'+id+'.webp');Image.fromarray(np.uint8(np.clip(arr,0,255))).save(out,'WEBP',quality=95,method=6)
 return {'asset':str(out.relative_to(root)),'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'size':[w,h],'source':'GreenKappa original terrain atlas + authored county route geometry'}
out=[draw_map('road',13821),draw_map('clearing',13822)]
(root/'data/county-layout-art.json').write_text(json.dumps(out,indent=2)+'\n')
