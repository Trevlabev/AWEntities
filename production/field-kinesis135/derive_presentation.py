"""Derive stable two-sided field crop geometry from already approved KINESIS sheets.
No new art is generated, and original animation frames are not changed.
"""
import json
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[2]
source=json.loads((root/'data/kinesis-iii-anima.json').read_text())['species']
out={'schema':1,'source':'data/kinesis-iii-anima.json','species':{}}
for id in ['AWE-081','AWE-082','AWE-099','AWE-100']:
 views=source[id]['views']; focus='focus' if 'focus' in views['front']['actions'] else 'anticipation'
 clips={'idle':('idle',1.0),'travel':('idle',1.35),'inspect':(focus,.92),'startle':('guard',1.0),'recognize':('recovery',.88),'rest':('idle',.48),'bleed':('manifestation',1.0),'display':(focus,.92)}
 r={'views':{},'clips':{}}
 for side in ['front','back']:
  bounds=[]
  for action in sorted(set(a for a,_ in clips.values())):
   a=views[side]['actions'][action]
   im=Image.open(root/a['path'].removeprefix('res://')).convert('RGBA');w,h=a['cell']
   assert im.width>=a['columns']*w
   for i in range(a['frames']):
    x=i%a['columns']*w;y=i//a['columns']*h
    assert y+h<=im.height
    alpha=im.crop((x,y,x+w,y+h)).getchannel('A')
    b=alpha.point(lambda v:255 if v>=8 else 0).getbbox()
    if b:bounds.append(b)
  x=max(0,min(b[0] for b in bounds)-4);y=max(0,min(b[1] for b in bounds)-4)
  right=min(w,max(b[2] for b in bounds)+4);bottom=min(h,max(b[3] for b in bounds)+4)
  r['views'][side]={'crop':[x,y,right-x,bottom-y]}
  assert right>x and bottom>y
 r['scale_bounds']=[max(v['crop'][2] for v in r['views'].values()),max(v['crop'][3] for v in r['views'].values())]
 for clip,(action,speed) in clips.items():
  duration=max(views[side]['actions'][action]['frames']/views[side]['actions'][action]['fps']/speed for side in ['front','back'])
  r['clips'][clip]={'action':action,'speed':speed,'duration':duration}
 out['species'][id]=r
(root/'data/field-kinesis-presentation.json').write_text(json.dumps(out,indent=2)+'\n')
