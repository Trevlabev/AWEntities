"""Technical sprite extraction for the original generated five-prop RGBA atlas.
No regenerated art or independent object replacement. Output names and alpha
normalization are deterministic and match the manifest. Requires Pillow, NumPy, SciPy.
Usage: python extract_folios.py master.png project_root
"""
import argparse, hashlib, json
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import label, binary_dilation, binary_erosion, binary_fill_holes, distance_transform_edt

p = argparse.ArgumentParser(); p.add_argument('master', type=Path); p.add_argument('root', type=Path); args = p.parse_args()
root=args.root; src=args.master; a=np.asarray(Image.open(src).convert('RGBA'))
assert a.shape==(1024,1536,4),a.shape
out=root/'assets/world/dressing';out.mkdir(parents=True,exist_ok=True)
names=['directorate','road','motel','astral','dark'];rows=[]
for i,name in enumerate(names):
    r,c=divmod(i,3);cell=a[r*512:(r+1)*512,c*512:(c+1)*512].copy();alpha=cell[:,:,3].astype(np.float32)
    labels,_=label(alpha>243);cnt=np.bincount(labels.ravel());cnt[0]=0
    core=binary_fill_holes(labels==cnt.argmax());inner=binary_erosion(core,iterations=2);edge=binary_dilation(core,iterations=1)&~inner
    _,ix=distance_transform_edt(~inner,return_indices=True);nearest=cell[ix[0],ix[1],:3]
    cell[edge,:3]=nearest[edge]
    coverage=np.where(inner,1.0,np.where(core,0.88,np.where(edge,0.22,0.0)))
    cell[:,:,3]=np.rint(coverage*255).astype(np.uint8);cell[cell[:,:,3]==0,:3]=0
    im=Image.fromarray(cell);im=im.crop(im.getbbox());im.thumbnail((448,448),Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',(im.width+8,im.height+8));canvas.alpha_composite(im,(4,4));dst=out/f'archive-folio-{name}.png';canvas.save(dst,optimize=True)
    rows.append({'region':name,'file':str(dst.relative_to(root)),'sha256':hashlib.sha256(dst.read_bytes()).hexdigest(),'size':list(canvas.size),'alpha_bbox':list(canvas.getbbox()),'master_cell':[c,r]})
(root/'data').mkdir(exist_ok=True)
(root/'data/field-evidence-art-manifest.json').write_text(json.dumps({'master_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'source':'original game prop atlas; five separately extracted transparent cells; high-opacity connected-object contour, one-pixel antialias and edge color decontamination, proportional resampling, 4px margin; no external art','rows':rows},indent=2)+'\n')
