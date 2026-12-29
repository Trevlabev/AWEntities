"""Authored realm scenery layered behind real map architecture. Exact state and
traversal masks come from canonical data and topology code; output is transparent
presentation only. No gameplay geometry is created."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt
import json,hashlib,re,sys
root=Path(sys.argv[1]).resolve();inputdir=Path(sys.argv[2]).resolve();out=root/'assets/world/dressing';S=48
D=json.loads((root/'data/reference.json').read_text())['maps'];T=json.loads((root/'data/traversal.json').read_text())
def bridges(file):
 src=(root/'scripts'/file).read_text();s=re.search(r'const BRIDGE\s*=\s*\[(.*?)\]',src,re.S).group(1)
 return [[int(a),int(b)] for a,b in re.findall(r'Vector2i\((\d+),(\d+)\)',s)]
EXTRA={'astral_gallery':bridges('AstralTopology.gd'),'dark_underpass':bridges('DarkTopology.gd')}
# Each location has a different scenic silhouette, not a re-colored shared map.
# x,y=center in canonical cells; scale=width in cells. Assets appear behind
# existing gameplay surfaces, deliberately separated from paths, including
# future committed dynamic spans.
A='astral-archive-megalith';G='astral-observation-megalith';J='astral-tribunal-megalith';R='astral-suspended-terraces'
W='dark-window-arcade';B='dark-alley-retaining-wall';I='dark-waiting-interior';U='dark-underpass-retaining-wall'
LAYOUT={
'astral':[(A,7.7,3.3,6.2,.55),(G,22.2,3.4,6.0,.54),(R,7.0,13.8,7.5,.77),(R,23.1,13.8,7.1,.65)],
'astral_approach':[(R,6.1,8.8,7.6,.71),(R,26.0,8.7,7.4,.71),(A,8.0,2.0,7.0,.44),(G,24.0,2.6,6.5,.52),(R,7.5,21.1,5.6,.67),(R,24.0,21.1,5.6,.66)],
'astral_vault':[(J,4.8,3.5,7.0,.69),(G,25.0,3.6,7.1,.57),(R,6.9,14.6,7.7,.7),(R,22.7,14.6,7.3,.7)],
'astral_archive':[(A,7.6,2.4,8.3,.71),(A,28.0,2.6,8.0,.67),(R,12.3,10.4,3.2,.65),(R,23.4,10.5,3.2,.65),(A,8.6,21.5,7.4,.67),(A,27.8,21.5,7.4,.62)],
'astral_gallery':[(G,16.8,6.5,5.7,.7),(G,17.0,18.5,5.9,.76),(R,3.0,13.7,5.6,.62),(G,32.2,22.6,6.5,.6),(R,9.2,1.4,5.4,.52)],
'astral_tribunal':[(J,8.0,4.3,8.9,.77),(J,30.2,4.3,8.8,.74),(R,5.5,21.1,7.5,.7),(J,32.4,21.0,7.5,.65)],
'dark_street':[(W,5.5,3.4,7.6,.98),(B,11.1,3.5,6.4,.90),(W,23.8,3.5,7.1,.94),(B,30.2,3.3,6.1,.88),(B,1.6,12.0,4.4,.92),(B,32.6,12.0,4.2,.90),(W,9.2,20.0,5.8,.9),(B,24.7,20.0,5.8,.88)],
'dark_station':[(I,5.1,1.4,7.0,1),(W,11.3,1.4,6.7,.93),(W,20.5,1.4,6.7,.93),(I,26.1,1.4,6.6,.98),(I,1.3,10.2,4.6,.86),(I,28.7,10.1,4.6,.86),(U,8.1,17.6,7.2,.83),(U,23.0,17.6,7.2,.83)],
'dark_platform':[(W,5.5,3.0,7.5,.93),(W,13.0,3.0,7.5,.92),(W,20.2,3.0,7.5,.92),(W,27.4,3.0,7.3,.92),(U,7.0,17.0,9.0,.95),(U,24.6,17.0,9.0,.95)],
'dark_underpass':[(U,7.0,4.3,10.1,.98),(U,18.0,9.5,7.2,.97),(U,3.0,13.2,5.4,.91),(U,18.2,19.4,7.8,.93),(U,31.3,17.0,7.3,.88),(B,23.0,1.8,6.2,.86)],
'dark_signal_house':[(U,6.5,2.8,8.0,.95),(U,26.0,2.8,8.0,.93),(B,2.0,11.2,5.0,.86),(B,31.4,11.2,5.0,.86),(U,7.1,20.1,8.7,.96),(U,27.2,20.3,8.7,.95)],
'dark_lost_property':[(I,4.5,1.5,6.0,.98),(I,14.5,1.5,6.0,.98),(B,1.1,8.5,4.4,.86),(B,17.8,8.6,4.4,.86),(U,5.1,12.8,6.2,.89),(U,14.3,12.8,6.2,.89)]
}
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
manifest=[]
for key,placements in LAYOUT.items():
 m=D[key];w=m['width']*S;h=m['height']*S
 protected=np.array(m['walk'],dtype=bool).reshape(m['height'],m['width'])
 for v in T.values():
  if v['map']==key:
   for x,y in v['cells']:protected[y,x]=True
 for x,y in EXTRA.get(key,[]):protected[y,x]=True
 # All canonical point and entrance cells must remain visible even if their
 # own authored point happens to stand just outside walk cells.
 for p in m['points']+m['doors']:protected[int(p['y']),int(p['x'])]=True
 forbidden=np.repeat(np.repeat(protected,S,axis=0),S,axis=1)
 clearance=distance_transform_edt(~forbidden)
 is_astral=key.startswith('astral')
 clip=np.clip((clearance-(S*.22 if is_astral else 0))/(S*.20 if is_astral else S*.025),0,1)
 if is_astral:
  # Preserve the physical cliff faces and route rims. Only pale existing void
  # receives the new remote suspended architecture.
  floor=Image.open(out/('finish-'+key.replace('_','-')+'.webp')).convert('RGB').resize((w,h),Image.Resampling.LANCZOS)
  pale=np.asarray(floor).mean(axis=2)
  clip*=np.clip((pale-120)/27,0,1)
 result=Image.new('RGBA',(w,h));accepted=[]
 for art,x,y,width,opacity in placements:
  im=Image.open(inputdir/('realm-'+art+'.png')).convert('RGBA')
  tw=int(width*S);th=int(im.height/im.width*tw);im=im.resize((tw,th),Image.Resampling.LANCZOS)
  layer=Image.new('RGBA',(w,h));layer.alpha_composite(im,(round(x*S-tw/2),round(y*S-th/2)))
  ar=np.asarray(layer).copy();total=ar[:,:,3].sum()
  ar[:,:,3]=(ar[:,:,3].astype(float)*clip*opacity).astype(np.uint8)
  surviving=float(ar[:,:,3].sum())/max(total,1)
  if surviving<.11:continue
  result=Image.alpha_composite(result,Image.fromarray(ar))
  accepted.append({'asset':art,'center':[x,y],'widthCells':width,'alphaCoverage':round(surviving,3)})
 mask=np.asarray(result)[:,:,3]
 assert not mask[forbidden].any(),key
 dest=out/('scenery-'+key.replace('_','-')+'.webp')
 result.save(dest,quality=93,method=5)
 manifest.append({'map':key,'asset':str(dest.relative_to(root)),'sha256':sha(dest),'size':[w,h],'placement':accepted,'protectedCells':int(protected.sum()),'additionalTopologyCells':EXTRA.get(key,[]),'protectedPixelsClear':True})
 print(key,len(accepted),int((mask>0).sum()),flush=True)
(root/'data/realm-scenery-manifest.json').write_text(json.dumps({'schema':1,'authority':'presentation only; every actual or possible route and point is masked','mapLayers':manifest},indent=2)+'\n')
