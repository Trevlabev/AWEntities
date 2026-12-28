from pathlib import Path
from PIL import Image
import hashlib,json
import numpy as np
from scipy.ndimage import label
root=Path(__file__).resolve().parents[1]
master=root/'production/chapter-masters/thirteen-prop-atlas.png'
im=Image.open(master).convert('RGBA');w,h=im.size
boxes=[('carrier-radio',(0,0,w//2,h//2)),('shelter-table',(w//2,0,w,h//2)),('coat-bench',(0,h//2,w//2,h)),('shelter-anchor',(w//2,h//2,w,h))]
manifest=[]
for name,box in boxes:
 a=np.array(im.crop(box))
 mask=a[:,:,3]>26;ids,n=label(mask)
 sizes=np.bincount(ids.ravel());sizes[0]=0;keep=ids==sizes.argmax()
 a[:,:,3]=np.where(keep,a[:,:,3],0)
 obj=Image.fromarray(a);obj=obj.crop(obj.getbbox());obj.thumbnail((240,240),Image.Resampling.LANCZOS)
 p=root/f'assets/world/dressing/chapter-{name}.png';obj.save(p,optimize=True)
 manifest.append({'asset':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'master':str(master.relative_to(root)),'masterSha256':hashlib.sha256(master.read_bytes()).hexdigest(),'crop':list(box),'rights':'original GreenKappa commissioned image generation','size':list(obj.size)})
(root/'data/thirteen-props-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
