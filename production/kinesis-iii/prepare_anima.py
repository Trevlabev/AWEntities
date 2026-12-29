"""Normalize original KINESIS III motion sheets; preserve all source archives in Drive."""
from pathlib import Path
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
import json,hashlib,sys
root=Path(__file__).resolve().parents[2];src=Path(sys.argv[1]);out=root/'assets/kinesis_iii/anima';out.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
jobs=[];registry={}
for pack in sorted(src.glob('ANIMA_0?')):
 m=json.load(open(pack/'manifest.json'));assert m['source_commit']=='21dd093e380f0d1aecc0b702292fceb9b8f77a83'
 for id,s in m['species'].items():
  registry[id]={'name':s['name'],'views':{}}
  for side,v in s['views'].items():
   registry[id]['views'][side]={'actions':{},'crop':None}
   for action,a in v['actions'].items():jobs.append((id,side,action,pack,a,m))
def convert(job):
 id,side,action,pack,a,m=job;p=pack/a['path'];im=Image.open(p).convert('RGBA')
 w,h=m['frame_size'];assert im.size==(w*m['columns'],h*m['rows'])
 al=im.getchannel('A');boxes=[]
 for i in range(a['frames']):
  x=i%m['columns']*w;y=i//m['columns']*h;b=al.crop((x,y,x+w,y+h)).point(lambda a:255 if a>=9 else 0).getbbox();assert b is not None
  boxes.append(b)
 r=[min(b[0] for b in boxes),min(b[1] for b in boxes),max(b[2] for b in boxes),max(b[3] for b in boxes)]
 f=out/(id+'-'+side+'-'+action+'.webp')
 im.save(f,'WEBP',quality=95,method=4,alpha_quality=100,exact=True)
 assert Image.open(f).convert('RGBA').getchannel('A').tobytes()==al.tobytes()
 row={'path':'res://'+str(f.relative_to(root)),'frames':int(a['frames']),'fps':float(m['fps']),'loop':bool(a['loop']),'cell':[w,h],'columns':int(m['columns']),'source_pack':pack.name,'source_sha256':sha(p),'runtime_sha256':sha(f),'bytes':f.stat().st_size}
 return id,side,action,row,r
with ThreadPoolExecutor(max_workers=4) as exe:
 for id,side,action,row,r in exe.map(convert,jobs):
  v=registry[id]['views'][side];v['actions'][action]=row
  c=v['crop'];v['crop']=r if c is None else [min(c[0],r[0]),min(c[1],r[1]),max(c[2],r[2]),max(c[3],r[3])]
for s in registry.values():
 for view in s['views'].values():
  l,t,r,b=view['crop'];l=max(0,l-8);t=max(0,t-8);r=min(320,r+8);b=min(320,b+8)
  view['crop']=[l,t,r-l,b-t]
manifest={'schema':1,'source_commit':'21dd093e380f0d1aecc0b702292fceb9b8f77a83','species':registry}
(root/'data/kinesis-iii-anima.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('ANIMA production',len(jobs),'original sheets',sum(a['bytes'] for s in registry.values() for v in s['views'].values() for a in v['actions'].values()),'bytes, exact alpha')
