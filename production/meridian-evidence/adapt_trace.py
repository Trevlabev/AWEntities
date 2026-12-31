"""Preserve actual illustrated instrument, adapt supplied MNF03 two-trace animation.
Original two traces are isolated from the rendered donor atlas, mapped into
the two established CRT windows. No invented quantitative or causal reading.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
import numpy as np,hashlib,json,sys
from scipy.ndimage import distance_transform_edt,gaussian_filter
q=Path(__file__).parent;root=q.parent.parent
basep=root/'assets/world/dressing/cross-domain-monitor.png'
donorp=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else q/'donor-trace_atlas.png'
base=Image.open(basep).convert('RGBA');donor=Image.open(donorp).convert('RGBA')
assert base.size==(512,366) and donor.size==(1464,1104)
# Only glass interiors, with gently faded edges; the casing, original bevels,
# bronze controls, patina, depth and contact silhouette stay pixel-identical.
targets=[(134,81,216,131),(254,82,334,132)]
sources=[(54,61,107,96),(120,64,173,99)]
tints=[np.array([165,219,198]),np.array([234,185,124])]
out=Image.new('RGBA',(256*6,183*6));preview=Image.new('RGB',(6*256,210),'#183125')
for n in range(36):
 frame=donor.crop(((n%6)*244+2,(n//6)*184+2,(n%6)*244+242,(n//6)*184+183))
 result=base.copy()
 for k,(target,source) in enumerate(zip(targets,sources)):
  im=np.array(frame.crop(source).convert('RGB'),dtype=float)
  # Donor's original luminous line appears on teal glass. Isolate only light
  # energy (not the rendered plastic housing, background grid or casing).
  light=np.clip((im.mean(2)-100)/105,0,1)**1.25
  mask=Image.fromarray((light*255).astype('uint8'),'L').resize((target[2]-target[0],target[3]-target[1]),Image.Resampling.BICUBIC)
  crop=np.array(base.crop(target),dtype=float)
  bright=crop[:,:,:3].mean(2)>100
  nearest=distance_transform_edt(bright,return_distances=False,return_indices=True)
  background=crop[nearest[0],nearest[1],:3]
  background=gaussian_filter(background,(.8,.8,0))*.83
  m=np.asarray(mask,dtype=float)/255
  halo=gaussian_filter(m,1.1)*.55
  rgb=background*(1-halo[:,:,None])+tints[k]*halo[:,:,None]
  rgb=rgb*(1-m[:,:,None])+tints[k]*m[:,:,None]
  # Fade the surround into authored glass perimeter, not a flat new window.
  h,w=m.shape;yy,xx=np.indices((h,w));feather=np.clip(np.minimum.reduce([xx,w-1-xx,yy,h-1-yy])/3,0,1)
  rgb=rgb*feather[:,:,None]+crop[:,:,:3]*(1-feather[:,:,None])
  patched=np.dstack((np.clip(rgb,0,255),crop[:,:,3])).astype('uint8')
  result.paste(Image.fromarray(patched),target[:2])
 cell=result.resize((256,183),Image.Resampling.LANCZOS);out.paste(cell,((n%6)*256,(n//6)*183))
 if n in [0,6,12,18,24,35]:
  j=[0,6,12,18,24,35].index(n);preview.paste(cell,(j*256,0),cell);ImageDraw.Draw(preview).text((j*256+10,186),f'FRAME {n+1:02} / 36',fill='#dce7df')
p=q/'meridian-independent-briefing.webp';out.save(p,lossless=True,method=6)
preview.save(q/'review.jpg',quality=92)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
(q/'manifest.json').write_text(json.dumps({'source_asset':'MNF-03-03 original trace_atlas.png from supplied production checkpoint','source_sha256':sha(donorp),'canonical_instrument':'cross-domain-monitor.png','instrument_sha256':sha(basep),'runtime':'meridian-independent-briefing.webp','runtime_sha256':sha(p),'frames':36,'fps':12,'cell':[256,183],'columns':6,'method':'Original donor trace isolated into canonical illustrated screen glass. No geometry replacement or invented values.'},indent=2)+'\n')
print(p.stat().st_size,sha(p))
