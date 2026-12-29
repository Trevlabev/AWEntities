"""Import original RESONANCE/LIMEN and matching canonical PARALLAX strips."""
from pathlib import Path
from PIL import Image
import json,hashlib,sys,shutil
root=Path(__file__).resolve().parents[2];src=Path(sys.argv[1]);out=root/'assets/kinesis_iii/effects';out.mkdir(parents=True,exist_ok=True)
registry={'schema':1,'moves':{},'exposure':{},'experiments':{},'projection':{},'props':{}}
def add(group,pack,name,path,frames,fps,cell,loop=False,impact=5):
 source=pack/path;im=Image.open(source).convert('RGBA');w,h=cell;assert im.size==(w*4,h*4)
 mask=im.getchannel('A');boxes=[]
 for i in range(frames):
  x=i%4*w;y=i//4*h;r=mask.crop((x,y,x+w,y+h)).point(lambda a:255 if a>=6 else 0).getbbox()
  if r is not None:boxes.append(r)
 assert boxes
 l=max(0,min(b[0] for b in boxes)-4);t=max(0,min(b[1] for b in boxes)-4);r=min(w,max(b[2] for b in boxes)+4);b=min(h,max(b[3] for b in boxes)+4)
 dest=out/(group+'-'+name+'.webp');shutil.copy2(source,dest)
 registry[group][name]={'path':'res://'+str(dest.relative_to(root)),'sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'frames':frames,'fps':fps,'cell':cell,'columns':4,'loop':loop,'crop':[l,t,r-l,b-t],'impact':impact}
pack=src/'RESONANCE';d=json.load(open(pack/'manifest.json'))
for name,a in d['moves'].items():add('exposure' if name.startswith('exposure_') else 'moves',pack,name,a['file'],a['frames'],a['fps'],d['size'],False,a['impact_frame'])
pack=src/'LIMEN';d=json.load(open(pack/'manifest.json'))
for name,a in d['experiments'].items():add('experiments',pack,name+'--'+a['experiment_id'],a['overlay'],a['frames'],d['fps'],d['cell'],False,6)
for name,a in d['projection'].items():add('projection',pack,name,a['overlay'],a['frames'],a['fps'],d['cell'],False,6)
pack=src/'PARALLAX_CANONICAL';d=json.load(open(pack/'manifest.json'))
for name,a in d['props'].items():
 if name=='ics-anchor-articulated':continue # retained for distinct comparison, no unvalidated footprint change
 add('props',pack,name,a['file'],a['frames'],a['fps'],d['frame_size'],True,0)
(root/'data/kinesis-iii-overlays.json').write_text(json.dumps(registry,indent=2)+'\n')
print({k:len(v) for k,v in registry.items() if isinstance(v,dict)},sum(p.stat().st_size for p in out.glob('*.webp')))
