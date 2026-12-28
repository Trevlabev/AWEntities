"""Derive twelve authored starter action textures from original production art."""
from pathlib import Path
from PIL import Image
import numpy as np,hashlib,argparse,json
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('source',type=Path);ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[2]);a=ap.parse_args()
 atlas=Image.open(a.source).convert('RGBA');w,h=atlas.size;result=[]
 for row,species in enumerate(['AWE-001','AWE-004','AWE-007']):
  for col,(side,pose) in enumerate([('front','alert'),('front','action'),('back','alert'),('back','action')]):
   crop=(round(col*w/4),round(row*h/3),round((col+1)*w/4),round((row+1)*h/3))
   im=atlas.crop(crop);alpha=np.array(im.getchannel('A'));ys,xs=np.where(alpha>35)
   assert len(ys)>1500 and xs.min()>1 and xs.max()<im.width-2 and ys.min()>1 and ys.max()<im.height-2,(row,col)
   box=(int(xs.min())-1,int(ys.min())-1,int(xs.max())+2,int(ys.max())+2)
   im=im.crop(box)
   # Source-resolution pose, one px transparent guard against filter edges.
   out=a.root/f'assets/sprites/action/{species}-{side}-{pose}.png';im.save(out,optimize=True)
   result.append(dict(species=species,side=side,pose=pose,source_sha256=sha(a.source),source_cell=crop,
     crop=list(box),runtime='res://'+str(out.relative_to(a.root)),sha256=sha(out),size=list(im.size),
     provenance='Original first-party AI-assisted GreenKappa Labs anatomical pose reference'))
 (a.root/'data/starter-action-art.json').write_text(json.dumps(result,indent=2)+'\n')
if __name__=='__main__':main()
