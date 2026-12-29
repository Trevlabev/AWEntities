"""Split original alpha atlases into isolated full silhouettes; retain masters privately."""
from PIL import Image,ImageDraw
from pathlib import Path
import sys,numpy as np,hashlib,json
from scipy.ndimage import label,binary_dilation,center_of_mass
root=Path(__file__).resolve().parents[2];source=Path(sys.argv[1])
specs=[
 ('dark-props-source.png',['dark-underpass-arch','dark-signal-facade','dark-switchgear-bank','dark-lost-counter'],'assets/world/dressing',640),
 ('boss-phase-source.png',['AWE-110-phase2','AWE-039-phase2'],'assets/sprites/boss-forms',640)]
manifest={}
for file,names,folder,size in specs:
 a=np.array(Image.open(source/file).convert('RGBA'));l,n=label(a[:,:,3]>80);count=np.bincount(l.ravel());ids=np.argsort(count[1:])[-len(names):][::-1]+1
 centers=center_of_mass(np.ones(a.shape[:2]),l,ids);main=sorted(zip(ids,centers),key=lambda v:(int(v[1][0]//(a.shape[0]/2)) if len(names)==4 else 0,v[1][1]))
 for i,(name,(ident,center)) in enumerate(zip(names,main)):
  selected=l==ident
  if len(names)==2 and i==0: # original floating crystal shards are part of Phantaxis
   for j in np.flatnonzero(count>30):
    if j==0 or j in ids:continue
    ys,xs=np.where(l==j)
    if xs.size and xs.mean()<900:selected|=(l==j)
  selected=binary_dilation(selected,iterations=3);b=a.copy();b[:,:,3][~selected]=0
  rgb=b[:,:,:3].astype(np.int16);red=(rgb[:,:,0]>170)&(rgb[:,:,0]>2*rgb[:,:,1])&(rgb[:,:,0]>2*rgb[:,:,2]);yellow=(rgb[:,:,0]>210)&(rgb[:,:,1]>180)&(rgb[:,:,2]<45);b[:,:,3][selected&(b[:,:,3]<190)&(red|yellow)]=0
  q=Image.fromarray(b,'RGBA');q=q.crop(q.getbbox());q.thumbnail((size-16,size-16),Image.Resampling.LANCZOS)
  # Tight cropped dimensions preserve the true world-foot anchor.
  dst=root/folder/(name+'.png');q.save(dst,optimize=True)
  manifest[str(dst.relative_to(root))]={'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),'source_sha256':hashlib.sha256((source/file).read_bytes()).hexdigest(),'dimensions':list(q.size),'rights':'Original GreenKappa Labs project art, founder-authorized use'}
(root/'data/realm-restoration-art.json').write_text(json.dumps(manifest,indent=2)+'\n')
