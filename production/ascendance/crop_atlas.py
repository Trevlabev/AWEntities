from pathlib import Path
from PIL import Image
from scipy.ndimage import distance_transform_edt,label
import numpy as np,argparse
parser=argparse.ArgumentParser();parser.add_argument('--master',type=Path,required=True);parser.add_argument('--out',type=Path,required=True);a=parser.parse_args();a.out.mkdir(parents=True,exist_ok=True)
src=Image.open(a.master).convert('RGBA');assert src.size==(1536,1024)
for y,id in enumerate(['AWE-033','AWE-045']):
 for x,pose in enumerate(['front','back','action']):
  arr=np.array(src.crop((x*512,y*512,x*512+512,y*512+512)));raw=arr[:,:,3].astype(float)
  core=raw>=78
  if id=='AWE-045' and pose=='back':
   lab,_=label(raw>78);areas=np.bincount(lab.ravel());areas[0]=0;core=lab==areas.argmax()
  dist=distance_transform_edt(~core);local=np.clip(((25 if id=='AWE-045' and pose=='back' else 26)-dist)/14,0,1);local=local*local*(3-2*local)
  yy,xx=np.indices((512,512));edge=np.minimum.reduce((xx,yy,511-xx,511-yy));fade=np.clip(edge/22,0,1);fade=fade*fade*(3-2*fade)
  alpha=(np.maximum(0,raw-18)*255/237*local*fade).round().astype('uint8');arr[:,:,3]=alpha;arr[alpha==0,:3]=0
  art=Image.fromarray(arr);art=art.crop(art.getbbox());art.thumbnail((490,490),Image.Resampling.LANCZOS);target=Image.new('RGBA',(512,512));target.alpha_composite(art,((512-art.width)//2,(512-art.height)//2));target.save(a.out/f'{id}-{pose}.png',optimize=True)
  if pose=='front':
   icon=target.crop(target.getbbox());icon.thumbnail((90,90),Image.Resampling.LANCZOS);can=Image.new('RGBA',(96,96));can.alpha_composite(icon,((96-icon.width)//2,(96-icon.height)//2));can.save(a.out/f'{id}-icon.png',optimize=True)
