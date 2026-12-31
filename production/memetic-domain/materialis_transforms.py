"""Derive camera-aligned runtime sheets from original MATERIALIS III.
Each family uses the union of source alpha bounds so all states share exact
anchors. Only selected narrative-appropriate variants are exported for placement."""
import sys,hashlib,zipfile,io,json
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'assets/materialis-iii/crisis';OUT.mkdir(parents=True,exist_ok=True)
z=zipfile.ZipFile(sys.argv[1]);reg=[]
families={'terminals':['astral','damp','broken'],'files':['astral','damp'],'jamb':['astral','damp'],'window':['astral','damp']}
for fam,variants in families.items():
 stills={v:Image.open(io.BytesIO(z.read('variants/'+fam+'_'+v+'.png'))).convert('RGBA') for v in ['base']+variants}
 atlas={v:Image.open(io.BytesIO(z.read('motion/'+fam+'_'+v+'.png'))).convert('RGBA') for v in variants}
 frames={}
 for v,im in atlas.items():
  w,h=im.width//6,im.height//4
  assert stills['base'].size==(w,h)
  frames[v]=[im.crop((i%6*w,i//6*h,(i%6+1)*w,(i//6+1)*h)) for i in range(24)]
 allim=list(stills.values())+[im for seq in frames.values() for im in seq]
 bounds=[im.getchannel('A').point(lambda p:255 if p>=10 else 0).getbbox() for im in allim];bounds=[b for b in bounds if b]
 box=(max(0,min(x[0] for x in bounds)-4),max(0,min(x[1] for x in bounds)-4),min(w,max(x[2] for x in bounds)+4),min(h,max(x[3] for x in bounds)+4))
 W,H=box[2]-box[0],box[3]-box[1]
 for v,im in stills.items():
  p=OUT/f'{fam}-{v}.webp';im.crop(box).save(p,quality=94,method=6)
  reg.append(dict(asset=str(p.relative_to(ROOT)),source=f'variants/{fam}_{v}.png',crop=list(box),sha256=hashlib.sha256(p.read_bytes()).hexdigest(),dimensions=[W,H]))
 for v,seq in frames.items():
  sheet=Image.new('RGBA',(W*6,H*4))
  for i,im in enumerate(seq):sheet.alpha_composite(im.crop(box),(i%6*W,i//6*H))
  p=OUT/f'{fam}-{v}-motion.webp';sheet.save(p,quality=93,method=5)
  reg.append(dict(asset=str(p.relative_to(ROOT)),source=f'motion/{fam}_{v}.png',crop=list(box),frames=24,frame_width=W,frame_height=H,sha256=hashlib.sha256(p.read_bytes()).hexdigest(),dimensions=[W*6,H*4]))
(ROOT/'data/materialis-crisis-provenance.json').write_text(json.dumps(dict(source='MATERIALIS III v1.0 original production archive',source_archive_sha256=hashlib.sha256(Path(sys.argv[1]).read_bytes()).hexdigest(),variants=reg),indent=2)+'\n')
print('Exported',len(reg),'original matched still and animated assets')
