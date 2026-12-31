"""Extract isolated modular rock architecture from supplied six-cell original master.
Alpha component segmentation, preserve exact original source and optical crop."""
import sys,hashlib,json
from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import label,find_objects,binary_dilation
p=Path(sys.argv[1]);root=Path(__file__).resolve().parents[2]
im=Image.open(p).convert("RGBA");a=np.array(im.getchannel('A'));labels,n=label(a>=16);sizes=np.bincount(labels.ravel());boxes=find_objects(labels)
top=sorted(range(1,len(sizes)),key=lambda k:sizes[k],reverse=True)[:6]
assert min(sizes[i] for i in top)>100000
coords=sorted(top,key=lambda l:(boxes[l-1][0].start//500,boxes[l-1][1].start))
names=['memetic-wall-bank','memetic-portal','memetic-escarpment','memetic-floor-slab','memetic-reel-archive','memetic-choir-monument']
manifest=[]
for name,k in zip(names,coords):
 mask=binary_dilation(labels==k,iterations=2);valid=np.where(mask,a,0).astype('uint8')
 crop=Image.fromarray(valid,'L').getbbox();assert crop
 layer=im.copy();layer.putalpha(Image.fromarray(valid,'L'));asset=layer.crop(crop);out=Image.new("RGBA",(asset.width+12,asset.height+12));out.alpha_composite(asset,(6,6))
 fp=root/'assets/world/dressing'/f'{name}.png';out.save(fp,optimize=True)
 manifest.append(dict(id=name,path=str(fp.relative_to(root)),sha256=hashlib.sha256(fp.read_bytes()).hexdigest(),dimensions=list(out.size),source_crop=list(crop),alpha=True))
(root/'data/memetic-architecture-provenance.json').write_text(json.dumps(dict(source_master_sha256=hashlib.sha256(p.read_bytes()).hexdigest(),source="Original GreenKappa Labs image-generated modular environment sheet, grounded in VOX Dominion donor artwork",assets=manifest),indent=2)+'\n')
print([(m['id'],m['dimensions']) for m in manifest])
