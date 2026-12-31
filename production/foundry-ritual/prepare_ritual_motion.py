from pathlib import Path
from PIL import Image,ImageDraw
from scipy.ndimage import label,find_objects,binary_dilation
import hashlib,json,sys,numpy as np
masters=Path(sys.argv[1]);dest=Path(sys.argv[2]);review=Path(sys.argv[3]);dest.mkdir(parents=True,exist_ok=True);review.mkdir(parents=True,exist_ok=True)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
cell=(384,320);ids={'AWE-062':'dialgeist','AWE-024':'portallax','AWE-061':'ringring','AWE-101':'hingelet'};manifest={}
for spec,name in ids.items():
 p=masters/(name+'.png');im=Image.open(p).convert('RGBA');rgba=np.asarray(im).copy();a=rgba[:,:,3]
 labels,n=label(a>32);counts=np.bincount(labels.ravel());counts[0]=0;objs=find_objects(labels);components=[i for i in np.argsort(counts)[-12:] if counts[i]>25000]
 assert len(components)==12
 rows=sorted(components,key=lambda i:objs[i-1][0].start)
 rows=[sorted(rows[r*4:(r+1)*4],key=lambda i:objs[i-1][1].start) for r in range(3)]
 images=[];sheet=Image.new('RGBA',(cell[0]*4,cell[1]*3))
 for row,group in enumerate(rows):
  for col,i in enumerate(group):
   y,x=objs[i-1];x0=max(0,x.start-4);x1=min(im.width,x.stop+4);y0=max(0,y.start-4);y1=min(im.height,y.stop+4)
   part=rgba[y0:y1,x0:x1].copy();region=labels[y0:y1,x0:x1]==i;keep=binary_dilation(region,iterations=3)
   # Remove low-alpha source noise completely, but preserve actual edge coverage.
   al=np.where(keep,part[:,:,3],0);al=np.clip((al.astype(float)-6.)*(255./244.),0,255).astype('uint8');part[:,:,3]=al;part[al==0,:3]=0
   obj=Image.fromarray(part,'RGBA');obj=obj.crop(obj.getchannel('A').getbbox())
   # Constant scale across all 12 poses; no per-frame stretching or hopping.
   scale=.88 if spec in ['AWE-062','AWE-101'] else .89 if spec=='AWE-024' else .91
   obj=obj.resize((round(obj.width*scale),round(obj.height*scale)),Image.Resampling.LANCZOS)
   bounds=obj.getchannel('A').getbbox();obj=obj.crop(bounds)
   assert obj.width<=cell[0]-12 and obj.height<=cell[1]-12
   bias=(-12 if row==1 and col==2 else -6 if row==1 and col==1 else 0)
   canvas=Image.new('RGBA',cell);canvas.alpha_composite(obj,((cell[0]-obj.width)//2+bias,310-obj.height))
   assert canvas.getchannel('A').getbbox()[3]==310
   sheet.alpha_composite(canvas,(col*cell[0],row*cell[1]));images.append(canvas)
 assert len({hashlib.sha256(x.tobytes()).hexdigest() for x in images})==12
 target=dest/(spec+'-front.webp');sheet.save(target,'WEBP',lossless=True,method=5)
 manifest[spec]={'path':'res://assets/sprites/ritual-motion/'+target.name,'cell':list(cell),'columns':4,'rows':3,'frames':12,'source_sha256':sha(p),'runtime_sha256':sha(target),'source':'foundry authored front pose library; original canonical art preserved','actions':{'idle':{'frames':[0,1,2,3,1,0],'fps':4.0,'loop':True},'signal':{'frames':[0,1,2,2,3,0],'fps':8.0,'loop':False},'press':{'frames':[0,4,5,6,7,0],'fps':9.0,'loop':False},'accept':{'frames':[0,8,9,10,11,0],'fps':7.0,'loop':False}}}
 preview=Image.new('RGBA',sheet.size,(27,31,38,255));preview.alpha_composite(sheet);preview.convert('RGB').resize((1152,720)).save(review/(spec+'-proof.jpg'),quality=94)
 print(spec,'12 independent alpha silhouettes; all soles 310;',target.stat().st_size,sha(target))
(dest/'manifest.json').write_text(json.dumps({'schema':1,'species':manifest},indent=2)+'\n')
