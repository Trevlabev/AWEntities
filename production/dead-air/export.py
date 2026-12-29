"""Derive aligned game assets from original private Dead Air source atlases."""
import argparse, hashlib, json
from pathlib import Path
from PIL import Image
ap=argparse.ArgumentParser()
ap.add_argument("sources",type=Path)
ap.add_argument("--root",type=Path,default=Path(__file__).resolve().parents[2])
args=ap.parse_args()
root=args.root
records=[];master_hashes={}
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def split(name,split_y=None):
 source=args.sources/name
 master_hashes[name]=sha(source)
 im=Image.open(source).convert("RGBA")
 w,h=im.size;mid=split_y or h//2;cells=[]
 for i in range(4):
  x0=(i%2)*w//2;x1=(i%2+1)*w//2;y0=0 if i<2 else mid;y1=mid if i<2 else h
  a=im.crop((x0,y0,x1,y1));alpha=a.getchannel('A').point(lambda n:0 if n<10 else n);a.putalpha(alpha)
  box=alpha.getbbox()
  assert box and box[0]>0 and box[1]>0 and box[2]<a.width and box[3]<a.height,(name,i,box,a.size)
  cells.append(a.crop(box))
 return cells
def save(a,paths,source):
 for path in paths:
  f=root/path
  a.save(f,quality=93,method=6) if f.suffix=='.webp' else a.save(f,optimize=True)
  records.append({'id':f.stem,'path':path,'master':source,'sha256':sha(f),'size':list(a.size),'alpha':True,'provenance':'GreenKappa Labs original image-generated production asset; no third-party game materials'})
props='dead-air-props-master.png';imgs=split(props)
for i,(key,a) in enumerate(zip(['deadair-radio','deadair-radio-quiet','deadair-shift-log','deadair-copy'],imgs)):
 height=max(imgs[0].height,imgs[1].height) if i<2 else a.height
 width=max(imgs[0].width,imgs[1].width) if i<2 else a.width
 canvas=Image.new('RGBA',(width+20,height+20));canvas.alpha_composite(a,((width+20-a.width)//2,height+10-a.height));canvas.thumbnail((480,480),Image.Resampling.LANCZOS)
 save(canvas,[f'assets/world/dressing/{key}.png'],props)
lena='lena-portrait-sprite-master.png';imgs=split(lena,646)
for i in [0,1]:
 a=imgs[i];a.thumbnail((408,408),Image.Resampling.LANCZOS);canvas=Image.new('RGBA',(432,432));canvas.alpha_composite(a,((432-a.width)//2,432-12-a.height))
 save(canvas,['assets/cinematic/portraits/lena.webp','assets/cinematic/portraits/expressions/lena-concern.webp'] if i==0 else ['assets/cinematic/portraits/expressions/lena-relieved.webp'],lena)
ph=max(imgs[i].height for i in [2,3]);pw=max(imgs[i].width for i in [2,3]);factor=256/ph
W=round(pw*factor)+16;H=272
for i,key in [(2,'idle'),(3,'talk')]:
 a=imgs[i].resize((round(imgs[i].width*factor),round(imgs[i].height*factor)),Image.Resampling.LANCZOS)
 canvas=Image.new('RGBA',(W,H));canvas.alpha_composite(a,((W-a.width)//2,H-8-a.height))
 save(canvas,['assets/sprites/actors/lena-'+key+'.png']+(['assets/sprites/map-lena.png'] if i==2 else []),lena)
m={'sourceSha256':master_hashes,'masterAtlases':2,'distinctRuntimeDerivatives':len(set(r['sha256'] for r in records)),'runtimeFiles':len(records),'assets':records}
(root/'data/dead-air-art-manifest.json').write_text(json.dumps(m,indent=2)+'\n')
print('QUALIFIED SOURCE EXPORT',m['runtimeFiles'],'runtime files',m['distinctRuntimeDerivatives'],'distinct visual derivatives')
