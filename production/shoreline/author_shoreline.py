"""Water-only visual shoreline refinement of existing outdoor terrain art.
Original floor plate, walk mask and tile ownership remain unchanged. Every
nonzero overlay pixel is inside a canonical, nonwalkable water tile.
"""
from pathlib import Path
import json,hashlib
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt,gaussian_filter,map_coordinates,label
q=Path(__file__).resolve().parent;root=q.parent.parent
maps=json.loads((root/'data/reference.json').read_text())['maps']
out=q/'runtime';out.mkdir(exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def smoothstep(lo,hi,x):
 t=np.clip((x-lo)/(hi-lo),0,1);return t*t*(3-2*t)
def noise(rng,h,w,scale):
 a=rng.random((max(3,h//scale+2),max(3,w//scale+2))).astype(np.float32)
 return np.asarray(Image.fromarray((a*255).astype('uint8')).resize((w,h),Image.Resampling.BICUBIC),dtype=float)/255-.5
records=[];review=[]
for i,(id,m) in enumerate(maps.items()):
 # Canonical exact cell polygons are the sole authority.
 cells=np.array(['water' in x for x in m['tiles']],dtype=bool).reshape(m['height'],m['width'])
 if not cells.any():continue
 assert not any(cells.flat[j] and m['walk'][j] for j in range(cells.size))
 basep=root/'assets/world/dressing'/('lastcall-gorge.webp' if id=='listening_gorge' else f'outdoor-{id}.webp')
 base=Image.open(basep).convert('RGB');w,h=base.size
 assert (w,h)==(m['width']*48,m['height']*48),(id,base.size)
 a=np.asarray(base,dtype=np.float32);mask=np.repeat(np.repeat(cells,48,0),48,1)
 dist,idx=distance_transform_edt(mask,return_indices=True)
 y,x=np.indices((h,w),dtype=np.float32);dy=y-idx[0];dx=x-idx[1]
 # Reflect the existing terrain material just across its edge. Only the
 # shoreline tint/texture is projected, not a new dry traversable cell.
 sy=np.clip(idx[0]-dy*.70,0,h-1);sx=np.clip(idx[1]-dx*.70,0,w-1)
 reflected=mask[np.rint(sy).astype(int),np.rint(sx).astype(int)]
 sy=np.where(reflected,idx[0],sy);sx=np.where(reflected,idx[1],sx)
 bank=np.stack([map_coordinates(a[:,:,k],[sy,sx],order=1,mode='nearest') for k in range(3)],2)
 rng=np.random.default_rng(1322026+i);broad=noise(rng,h,w,65);medium=noise(rng,h,w,19);fine=noise(rng,h,w,5)
 # Thin, irregular wet edge and submerged silt. Distances are in source
 # pixels (48/tile), so 8 pixels is only four Godot units, never an extra cell.
 rounded=gaussian_filter(mask.astype(np.float32),9.0)
 # Rounded coves stay entirely within blocked water: deeper wet banks at corners.
 width=np.clip(12.0+15*broad+8*medium+np.maximum(0,.58-rounded)*20,4.0,23.0)
 dry_bank=bank.copy() if id=="broadcast_ridge" else None
 wet=smoothstep(0,6.5,dist)
 bank=bank*(.98-.34*wet[:,:,None])+np.array([4,12,10])[None,None,:]*wet[:,:,None]
 shallow_mix=np.clip((.25+medium*.21)*(1-smoothstep(5,21,dist)),0,1)
 water=a*(1-shallow_mix[:,:,None])+np.array([54,86,79])[None,None,:]*shallow_mix[:,:,None]
 shore=smoothstep(0,width,dist)
 color=bank*(1-shore[:,:,None])+water*shore[:,:,None]
 # Broadcast Ridge contains isolated rectangular blocked wetlands, not a river.
 # Form visibly irregular water basins within each impassable marsh footprint.
 # The corner terrain remains saturated mud, never a falsely dry traversable cell.
 pond_alpha=None
 if id=="broadcast_ridge":
  components,num=label(mask);pond_alpha=np.zeros_like(dist,dtype=np.float32)
  for k in range(1,num+1):
   comp=components==k;yy,xx=np.nonzero(comp)
   if not len(xx):continue
   left,right,top,bottom=xx.min(),xx.max(),yy.min(),yy.max()
   cx=(left+right)/2;cy=(top+bottom)/2
   rx=max(1,(right-left)*.49);ry=max(1,(bottom-top)*.48)
   form=np.abs((x-cx)/rx)**2.40+np.abs((y-cy)/ry)**2.40
   form+=broad*.35+medium*.15
   water_core=(1-smoothstep(.73,1.02,form))*comp
   # Wet ground is continuous with the original adjacent terrain, muted into
   # the dark brown/green saturation of a bog. No artificial outlined rim.
   marsh=dry_bank*(.96-.08*wet[:,:,None])+np.array([2,2,1])[None,None,:]
   pond_color=marsh*(1-water_core[:,:,None])+water*water_core[:,:,None]
   color[comp]=pond_color[comp]
   pond_alpha[comp]=1-water_core[comp]
 # Silt erosion, wet moss and fragmented reflected glints; damped texture
 # is matched to the same original water/land art, not flat colored polygons.
 shimmer=(np.exp(-((dist-width*.82)/2.0)**2)*np.clip(.25+medium+fine,0,1))*mask
 color+=shimmer[:,:,None]*np.array([7,12,9])
 blend=(1-smoothstep(np.maximum(13,width),np.maximum(22,width+8),dist))*mask
 if pond_alpha is not None:blend=np.maximum(blend,pond_alpha)*mask
 og=Image.fromarray(np.dstack((np.clip(color,0,255).astype('uint8'),np.round(blend*255).astype('uint8'))),'RGBA')
 # Sparse actual authored wet-stone detail along the edge. Avoid the
 # existing handcrafted listening gorge, and the bridge approach cells.
 if id!="listening_gorge":
  land_kind=np.array([t.split("-")[1] for t in m["tiles"]]).reshape(m["height"],m["width"])
  rockfiles=[root/"assets/world/dressing/forest-moss-boulder.png",root/"assets/world/dressing/forest-basalt-outcrop.png"]
  rockbank=[Image.open(p).convert("RGBA").crop(Image.open(p).convert("RGBA").getbbox()) for p in rockfiles]
  candidates=np.argwhere((dist>=5)&(dist<=10)&(rounded>.40))
  rng.shuffle(candidates)
  rocks=[];detail=Image.new("RGBA",(w,h))
  for yy,xx in candidates:
   if len(rocks)>=max(5,int(cells.sum()/2.6)):break
   # original bridge and door paths remain clean; only edge water.
   if land_kind[int(idx[0,yy,xx])//48,int(idx[1,yy,xx])//48] in ["wood"]:continue
   if any((xx-rx)**2+(yy-ry)**2<64**2 for ry,rx in rocks):continue
   if rng.random()>.60:continue
   rock=rockbank[int(rng.integers(0,len(rockbank)))].copy()
   size=int(rng.integers(16,35));rock.thumbnail((size,max(13,int(size*.82))),Image.Resampling.LANCZOS)
   if rng.random()<.5:rock=rock.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
   arock=np.asarray(rock).copy();arock[:,:,:3]=np.clip(arock[:,:,:3].astype(float)*np.array([.77,.86,.84]),0,255)
   rock=Image.fromarray(arock);detail.alpha_composite(rock,(int(xx-rock.width/2),int(yy-rock.height/2)))
   rocks.append((int(yy),int(xx)))
  det=np.asarray(detail).copy();det[:,:,3]=np.round(det[:,:,3]*mask).astype("uint8")
  og=Image.alpha_composite(og,Image.fromarray(det,"RGBA"))
 aa=np.asarray(og)
 assert not np.any((aa[:,:,3]>0)&~mask)
 # Preserve all nonwater pixels and transparent hidden RGB for compact native atlas.
 aa=aa.copy();aa[aa[:,:,3]==0,:3]=0;og=Image.fromarray(aa,'RGBA')
 path=out/f'shoreline-{id.replace("_","-")}.webp';og.save(path,lossless=True,method=6)
 composited=Image.alpha_composite(base.convert('RGBA'),og).convert('RGB')
 assert np.array_equal(np.asarray(composited)[~mask],np.asarray(base)[~mask])
 # Sample the largest water edge vicinity for before/after visual comparison.
 near=np.argwhere((dist>=5)&(dist<10))
 yy,xx=near[len(near)//2];l=max(0,min(w-480,int(xx)-240));t=max(0,min(h-290,int(yy)-145))
 review.append((id,base.crop((l,t,l+480,t+290)),composited.crop((l,t,l+480,t+290))))
 records.append({'map':id,'source':basep.name,'source_sha256':sha(basep),'overlay':path.name,'overlay_sha256':sha(path),'dims':[w,h],'affected_pixels':int(np.count_nonzero(aa[:,:,3])),'walkable_pixels_changed':0,'water_cells':int(cells.sum()),'mask_sha256':hashlib.sha256(json.dumps(m['walk'],separators=(',',':')).encode()).hexdigest()})
 print(id,int(cells.sum()),path.stat().st_size)
sheet=Image.new('RGB',(960,318*len(review)),'#1b2021');d=ImageDraw.Draw(sheet)
for i,(n,before,after) in enumerate(review):
 y=i*318;d.text((8,y+4),n+'  BEFORE',fill='#e9ede6');d.text((490,y+4),'AFTER  /  blocked water only',fill='#e9ede6');sheet.paste(before,(0,y+23));sheet.paste(after,(480,y+23))
sheet.save(q/'shoreline-review.jpg',quality=93)
(q/'manifest.json').write_text(json.dumps({'authority':'visual-only masked overlays, no tiles/collision/objects/coordinates altered','records':records},indent=2)+'\n')
