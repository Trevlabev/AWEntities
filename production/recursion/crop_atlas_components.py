"""Deterministic atlas export by six actual connected silhouette cores, no fixed-cell cuts."""
from pathlib import Path
from PIL import Image,ImageDraw
from scipy.ndimage import label,find_objects,distance_transform_edt
import numpy as np,argparse,json,hashlib
ap=argparse.ArgumentParser();ap.add_argument('--master',type=Path,required=True);ap.add_argument('--ids',nargs='+',required=True);ap.add_argument('--out',type=Path,required=True)
a=ap.parse_args();a.out.mkdir(parents=True,exist_ok=True);arr=np.array(Image.open(a.master).convert('RGBA'));assert len(a.ids) in (1,2); n=len(a.ids)*3
raw=arr[:,:,3].astype(np.float32);labels,_=label(raw>=78);areas=np.bincount(labels.ravel());areas[0]=0
keys=np.argsort(areas)[-n:];assert all(areas[k]>20000 for k in keys)
objects=find_objects(labels);centers={k:((objects[k-1][1].start+objects[k-1][1].stop)/2,(objects[k-1][0].start+objects[k-1][0].stop)/2) for k in keys}
ordered=sorted(keys,key=lambda k:centers[k][1]);ordered=sorted(ordered[:3],key=lambda k:centers[k][0])+sorted(ordered[3:],key=lambda k:centers[k][0])
if len(a.ids)==2: assert all(centers[k][1]<arr.shape[0]/2 for k in ordered[:3]) and all(centers[k][1]>arr.shape[0]/2 for k in ordered[3:])
big=np.where(np.isin(labels,keys),labels,0);d,idx=distance_transform_edt(big==0,return_indices=True);nearest=big[idx[0],idx[1]]
fade=np.clip((28-d)/15,0,1);fade=fade*fade*(3-2*fade)
records=[]; contact=Image.new('RGB',(1536,540*len(a.ids)),'#17242b');draw=ImageDraw.Draw(contact)
for j,k in enumerate(ordered):
 id=a.ids[j//3];pose=['front','back','action'][j%3]
 mask=(nearest==k)
 out=arr.copy();alpha=np.uint8(np.clip((raw-14)*255/241*fade*mask,0,255)+.5);out[:,:,3]=alpha;out[alpha==0,:3]=0
 art=Image.fromarray(out);box=art.getbbox();assert box
 art=art.crop(box);art.thumbnail((490,490),Image.Resampling.LANCZOS);target=Image.new('RGBA',(512,512));target.alpha_composite(art,((512-art.width)//2,(512-art.height)//2))
 p=a.out/f'{id}-{pose}.png';target.save(p,optimize=True)
 assert target.getbbox()[0]>0 and target.getbbox()[2]<512
 contact.paste(target,(j%3*512,j//3*540+25),target);draw.text((j%3*512+10,j//3*540+5),f'{id} {pose}',fill='white')
 records.append({'id':id,'pose':pose,'source_core':int(k),'source_bbox':list(box),'file':p.name,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
 if pose=='front':
  icon=target.crop(target.getbbox());icon.thumbnail((90,90),Image.Resampling.LANCZOS);can=Image.new('RGBA',(96,96));can.alpha_composite(icon,((96-icon.width)//2,(96-icon.height)//2));can.save(a.out/f'{id}-icon.png',optimize=True)
contact.save(a.out/'contact.jpg',quality=91);(a.out/'crop-manifest.json').write_text(json.dumps(records,indent=2));print('exported',len(records),'complete poses and icons')
