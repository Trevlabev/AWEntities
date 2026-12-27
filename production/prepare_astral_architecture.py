from pathlib import Path
from PIL import Image
import numpy as np,json,hashlib
R=Path(__file__).resolve().parents[1];p=R/'production/world-masters/astral-architecture-master.png';im=Image.open(p).convert('RGBA');o=R/'assets/world/dressing';items={'astral-folded-structure':(65,28,619,587),'astral-suspended-stack':(785,0,1160,600),'astral-fractured-terraces':(58,602,625,1195),'astral-facet-cluster':(755,612,1220,1170)};rows=[]
for key,b in items.items():
 a=np.array(im.crop(b));a[:,:,3][a[:,:,3]<6]=0;out=Image.fromarray(a);out.thumbnail((256,256),Image.Resampling.LANCZOS);path=o/(key+'.png');out.save(path,optimize=True);rows.append({'asset':str(path.relative_to(R)),'dimensions':out.size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
(R/'data/astral-architecture-manifest.json').write_text(json.dumps({'provenance':'Original AI-assisted GKL conceptual architecture, no third-party assets. Exact source atlas retained privately. Runtime art decorative void-only, no gameplay geometry.','masterSha256':hashlib.sha256(p.read_bytes()).hexdigest(),'assets':rows},indent=2)+'\n')
