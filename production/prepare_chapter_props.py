"""Crop original authorized generated atlas into transparent runtime prop derivatives.
Use canonical collision/interaction anchors unchanged. Source preserved privately.
The breakfast table is a retained-memory projection only, never a second physical item.
"""
from pathlib import Path
from PIL import Image
import numpy as np,hashlib,json
from scipy.ndimage import label
root=Path(__file__).resolve().parents[1]
master=root/'production/chapter-masters/twelve-pines-props-atlas.png'
im=Image.open(master).convert('RGBA')
names=['writing-bureau','open-suitcase','tea-table','cassette-recorder','disconnected-tv','breakfast-table']
# Explicit cells include the complete silhouettes, avoiding adjacent props.
boxes=[(0,0,512,530),(512,0,1024,530),(1024,0,1536,530),(0,550,512,1024),(512,550,1024,1024),(1000,550,1536,1024)]
rows=[]
for name,box in zip(names,boxes):
 cell=np.array(im.crop(box));a=cell[:,:,3]
 a[:]=np.where(a<26,0,a)
 components,count=label(a>0);sizes=np.bincount(components.ravel());sizes[0]=0;largest=int(sizes.argmax());a[components!=largest]=0
 layer=Image.fromarray(cell);bounds=layer.getbbox();assert bounds,name
 layer=layer.crop(bounds);layer.thumbnail((240,240),Image.Resampling.LANCZOS)
 dst=root/'assets/world/dressing'/('chapter-'+('memory-table' if name=='breakfast-table' else name)+'.png')
 layer.save(dst)
 rows.append({'id':name,'source_crop':box,'alpha_bounds':bounds,'runtime':str(dst.relative_to(root)),'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),'status':'runtime derivative' if name!='breakfast-table' else 'retained-memory projection, visible only after shared-refuge state opens; never a physical item'})
(root/'data/chapter-props-manifest.json').write_text(json.dumps({'source':'production/chapter-masters/twelve-pines-props-atlas.png','master_sha256':hashlib.sha256(master.read_bytes()).hexdigest(),'provenance':'original generated GreenKappa Labs development assets','items':rows},indent=2)+'\n')
