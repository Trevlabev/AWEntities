"""Preserve supplied synchronized masks and actor atlases exactly; no lossy mask editing."""
from pathlib import Path
from PIL import Image
import json,hashlib,shutil,sys
root=Path(__file__).resolve().parents[2];src=Path(sys.argv[1]);out=root/'assets/kinesis_iii/vitalis';out.mkdir(parents=True,exist_ok=True)
registry={'schema':1,'source_commit':'21dd093e380f0d1aecc0b702292fceb9b8f77a83','frame_size':[160,208],'columns':8,'directions':['down','left','right','up'],'pivot':[80,200],'recruit':{},'npc':{}}
def add(pack,a,rows):
 src=pack/a['file'];p=out/src.name;shutil.copy2(src,p);im=Image.open(p)
 assert im.size==(1280,208*rows)
 return dict(path='res://'+str(p.relative_to(root)),fps=a['fps'],loop=a['loop'],sha256=hashlib.sha256(p.read_bytes()).hexdigest())
for pack in sorted(src.glob('VITALIS_0?')):
 m=json.load(open(pack/'manifest.json'));assert m['source_commit']==registry['source_commit'];assert m['directions']==registry['directions']
 for id,s in m['recruit'].items():
  registry['recruit'][id]={k:{act:add(pack,a,4) for act,a in actions.items()} for k,actions in s.items()}
  assert len(registry['recruit'][id])==7
 for role,s in m['npc'].items():registry['npc'][role]={act:add(pack,a,1) for act,a in s.items()}
(root/'data/kinesis-iii-vitalis.json').write_text(json.dumps(registry,indent=2)+'\n')
print('VITALIS native source atlases',len(list(out.glob('*.webp'))),'bytes',sum(p.stat().st_size for p in out.glob('*.webp')))
