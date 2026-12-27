"""Prepare original approved-character pose atlas as transparent aligned game sprites."""
from PIL import Image
import pathlib,hashlib,json,sys,numpy as np
from scipy.ndimage import label
master=pathlib.Path(sys.argv[1]);out=pathlib.Path(__file__).resolve().parents[2]/'assets/sprites/actors';out.mkdir(exist_ok=True)
im=Image.open(master).convert('RGBA');w,h=im.size;records=[]
roles=tuple(sys.argv[2:4]) if len(sys.argv)>=4 else ('rhea','vale')
for row,role in enumerate(roles):
 for col,pose in enumerate(('idle','talk','step','concern')):
  cell=im.crop((round(col*w/4),round(row*h/2),round((col+1)*w/4),round((row+1)*h/2)))
  a=np.array(cell.getchannel('A'));labels,num=label(a>65)
  counts=np.bincount(labels.ravel());counts[0]=0;largest=int(np.argmax(counts));mask=labels==largest
  # Alpha bounding box of the primary connected sprite, allowing 3px edge padding.
  yy,xx=np.where(mask);bbox=(max(0,int(xx.min())-3),max(0,int(yy.min())-3),min(cell.width,int(xx.max())+4),min(cell.height,int(yy.max())+4))
  core=cell.crop(bbox);height=184;width=round(core.width*height/core.height);assert width<=140,(role,pose,width)
  frame=Image.new('RGBA',(144,200));frame.alpha_composite(core.resize((width,height),Image.Resampling.NEAREST),(round((144-width)/2),192-height))
  p=out/f'{role}-{pose}.png';frame.save(p);records.append({'role':role,'pose':pose,'file':str(p.relative_to(out.parent.parent.parent)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'cell':list(bbox),'baseline':192,'canvas':[144,200]})
manifest={'masterSHA256':hashlib.sha256(master.read_bytes()).hexdigest(),'provenance':'Original first-party pose production based on existing Rhea/Vale role sprite assets; private master retained. Technical normalization only.','frames':records}
manifest['provenance']='Original first-party pose production matching existing '+', '.join(roles)+' character sprites; private master retained. Technical normalization only.'
(out/('pose-manifest.json' if roles==('rhea','vale') else '-'.join(roles)+'-pose-manifest.json')).write_text(json.dumps(manifest,indent=2)+'\n')
assert len({r['sha256'] for r in records})==8
print('Prepared eight distinct original character poses')
