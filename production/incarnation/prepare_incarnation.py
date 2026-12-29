from pathlib import Path
from PIL import Image
import hashlib,json,numpy as np,argparse
p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--input',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
a.out.mkdir(parents=True,exist_ok=True);m=json.loads((a.repo/'data/kinesis-iii-anima.json').read_text())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
# New six animated cues coexist with proven guards, binding reactions, victory and collapse.
# Prior idle/attack/hit entries are preserved as fallback bank aliases.
actions={1:'idle',2:'anticipation',3:'attack',4:'hit',5:'recovery',6:'manifestation'}
records=[]
for id,species in m['species'].items():
 group='Cycles_0'+str((int(id[-3:])-1)//3+1)
 for side,v in species['views'].items():
  box=v['crop']; union=[box[0],box[1],box[0]+box[2],box[1]+box[3]]
  for index,action in actions.items():
   f=a.input/group/'atlases'/f'{id}-{side}-{index}.png'
   src=Image.open(f).convert('RGBA');assert src.size==(1280,1280)
   for i in range(16):
    alpha=src.crop((i%4*320,i//4*320,(i%4+1)*320,(i//4+1)*320)).getchannel('A')
    b=alpha.point(lambda a:255 if a>8 else 0).getbbox()
    if b:union=[min(union[0],b[0]),min(union[1],b[1]),max(union[2],b[2]),max(union[3],b[3])]
   dst=a.out/f'{id}-{side}-{action}.webp';src.save(dst,quality=86,alpha_quality=100,method=5)
   dec=Image.open(dst).convert('RGBA');assert dec.size==src.size
   # WebP alpha coding is lossless; RGB remains detailed at native projected size.
   assert np.array_equal(np.array(src.getchannel('A')),np.array(dec.getchannel('A')))
   if action in v['actions']:v['actions']['prior_'+action]=v['actions'][action]
   row=dict(path='res://assets/incarnation/anima/'+dst.name,frames=16,fps=16.0,loop=action=='idle',cell=[320,320],columns=4,source_pack='INCARNATION_'+group,source_sha256=sha(f),runtime_sha256=sha(dst),bytes=dst.stat().st_size)
   v['actions'][action]=row;records.append(dict(id=id,side=side,action=action,**row))
  v['crop']=[union[0],union[1],union[2]-union[0],union[3]-union[1]]
(a.out/'kinesis-iii-anima.json').write_text(json.dumps(m,indent=2)+'\n')
(a.out/'manifest.json').write_text(json.dumps(records,indent=2)+'\n')
print(len(records),'qualified runtime action atlases',sum(r['bytes'] for r in records),'bytes; exact alpha and stable shared crop')
