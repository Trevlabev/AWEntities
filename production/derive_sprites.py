from PIL import Image
from pathlib import Path
import numpy as np,json,sys,hashlib
r=Path(__file__).resolve().parents[1]
base=r/'reference/knurl-mobiform-master.png';f=Image.open(base).convert('RGBA')
out=r/'assets/sprites';(out/'action').mkdir(exist_ok=True)
def extract(img,box):
 # Ignore tiny isolated alpha speckles, preserve all substantial anatomy.
 k=img.crop(box);a=np.array(k.getchannel('A'))
 # The original model outputs genuinely transparent pixel data; remove
 # only isolated speckles outside all connected substantive components.
 from scipy.ndimage import label
 labels,n=label(a>12)
 sizes=np.bincount(labels.ravel());sizes[0]=0
 keep=sizes[labels]>50
 mask=np.where(keep,a,0).astype('uint8')
 # Avoid fringe of matte elements without cutting solid pixels.
 k.putalpha(Image.fromarray(mask));return k.crop(k.getchannel('A').getbbox())
def place(k,w,h):
 k.thumbnail((w,h),Image.Resampling.LANCZOS);p=Image.new('RGBA',(512,512));p.alpha_composite(k,((512-k.width)//2,500-k.height));return p
def cells(img,split_y):
 w,h=img.size;return [(0,0,w//2,split_y),(w//2,0,w,split_y),(0,split_y,w//2,h),(w//2,split_y,w,h)]
records=[]
def write(sprite,path,master,rect):
 sprite.save(path);records.append({'path':str(path.relative_to(r)),'source':master.name,'sourceRect':list(rect),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'dimensions':list(sprite.size),'alpha_bbox':sprite.getchannel('A').getbbox()})
for i,rect in enumerate(cells(f,460)):
 id='AWE-091' if i<2 else 'AWE-092';side='front' if i%2==0 else 'back';pic=place(extract(f,rect),410 if i<2 else 478,360 if i<2 else 480)
 write(pic,out/(id+'-'+side+'.png'),base,rect)
 if side=='front':
  icon=pic.crop(pic.getchannel('A').getbbox());icon.thumbnail((60,60),Image.Resampling.LANCZOS);canvas=Image.new('RGBA',(64,64));canvas.alpha_composite(icon,((64-icon.width)//2,(64-icon.height)//2));write(canvas,out/(id+'-icon.png'),base,rect)
if len(sys.argv)>1:
 action=Path(sys.argv[1]);img=Image.open(action).convert('RGBA')
 # Grid split checked visually before supplying action master.
 split=int(sys.argv[2]) if len(sys.argv)>2 else img.height//2
 for i,rect in enumerate(cells(img,split)):
  id='AWE-091' if i<2 else 'AWE-092';side='front' if i%2==0 else 'back';pose=place(extract(img,rect),440 if i<2 else 490,460 if i<2 else 480)
  write(pose,out/'action'/(id+'-'+side+('-alert.png' if i<2 else '-action.png')),action,rect)
(r/'data/paradox-native-art-manifest.json').write_text(json.dumps({'source':'Original image-generation illustrations for AWEntities, referenced only approved current first-party in-game artwork; original alpha atlas retained.','registry':['AWE-091','AWE-092'],'masters':[{'name':m.name,'sha256':hashlib.sha256(m.read_bytes()).hexdigest()} for m in [base]+([action] if len(sys.argv)>1 else [])],'derivatives':records},indent=2)+'\n')
print('derived',len(records),'images')
