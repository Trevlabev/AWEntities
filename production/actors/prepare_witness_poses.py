"""Full-resolution first-party models for existing June, Inez and Cal.
Retain original characters/story/wardrobe; pose frames share a stable foot anchor.
"""
from PIL import Image
from pathlib import Path
import json,argparse,hashlib,numpy as np
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('master',type=Path);ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[2]);a=ap.parse_args()
 im=Image.open(a.master).convert('RGBA');w,h=im.size
 result=[]
 for i,role in enumerate(['june','inez','cal']):
  for j,pose in enumerate(['idle','talk','step','concern']):
   box=(round(j*w/4),round(i*h/3),round((j+1)*w/4),round((i+1)*h/3))
   cell=im.crop(box);alpha=np.asarray(cell.getchannel('A'));ys,xs=np.where(alpha>35)
   assert len(ys)>3000 and xs.min()>2 and ys.min()>2 and xs.max()<cell.width-2 and ys.max()<cell.height-2
   bounds=(int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1));cut=cell.crop(bounds)
   ratio=min(184/cut.height,132/cut.width);asset=cut.resize((round(cut.width*ratio),round(cut.height*ratio)),Image.Resampling.LANCZOS)
   final=Image.new('RGBA',(144,200));final.alpha_composite(asset,((144-asset.width)//2,192-asset.height))
   path=a.root/f'assets/sprites/actors/{role}-{pose}.png';final.save(path,optimize=True)
   result.append({'role':role,'pose':pose,'source_sha256':sha(a.master),'cell':list(box),'crop':list(bounds),'runtime':'res://'+str(path.relative_to(a.root)),'runtime_sha256':sha(path),'size':[144,200]})
   if pose=='idle':
    p=a.root/f'assets/sprites/map-{role}.png';final.save(p,optimize=True)
    result.append({'role':role,'pose':'overworld','source_sha256':sha(a.master),'runtime':'res://'+str(p.relative_to(a.root)),'runtime_sha256':sha(p),'size':[144,200]})
 (a.root/'data/witness-full-resolution-art.json').write_text(json.dumps(result,indent=2)+'\n')
if __name__=='__main__':main()
