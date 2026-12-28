"""Prepare authored original atlas crops without replacing source masters.
Usage: python production/prepare_expedition_architecture.py STREET.png ASTRAL.png
"""
import sys,json,hashlib
from PIL import Image
from pathlib import Path
r=Path(__file__).resolve().parents[1];out=r/'assets/world/dressing'
street,astral=map(Path,sys.argv[1:3])
# Explicit artist-reviewed source cell extents. Omit atlas separators.
rows=[(street,'expedition-brick-shop',(35,0,855,590)),
      (street,'expedition-news-kiosk',(904,0,1536,590)),
      (street,'expedition-railcar',(0,610,884,1024)),
      (street,'expedition-station-bench',(905,610,1536,1024)),
      (astral,'expedition-folded-stair',(0,0,640,580)),
      (astral,'expedition-terraced-ring',(650,0,1312,565)),
      (astral,'expedition-fractured-sculpture',(0,584,554,1199)),
      (astral,'expedition-observatory',(560,575,1312,1199))]
p=r/'data/realm-art-manifest.json';j=json.loads(p.read_text())
for src,name,box in rows:
    im=Image.open(src).convert('RGBA').crop(box)
    b=im.getchannel('A').point(lambda x:255 if x>=18 else 0).getbbox()
    im=im.crop(b);im.thumbnail((640,640),Image.Resampling.LANCZOS)
    f=out/(name+'.png');im.save(f,optimize=True)
    j['runtime'][str(f.relative_to(r))]=hashlib.sha256(f.read_bytes()).hexdigest()
j['architectureMasters']={label:hashlib.sha256(src.read_bytes()).hexdigest() for label,src in [('street',street),('astral',astral)]}
p.write_text(json.dumps(j,indent=2)+'\n')
