"""Validate normalized glyph deliverables and generate inspectable color-vision proofs."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np, json, xml.etree.ElementTree as ET, hashlib
root=Path('.');out=root/'production/affinities'
data=json.load(open('data/affinity-presentation.json'));canon=json.load(open('data/reference.json'))['affinity']['types']
assert [r['id'] for r in data['records']]==canon and len(set(canon))==15
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def lum(c):
 x=[int(c[i:i+2],16)/255 for i in (1,3,5)]
 return sum(v*(q/12.92 if q<=.04045 else ((q+.055)/1.055)**2.4) for v,q in zip((.2126,.7152,.0722),x))
def ratio(x,y):
 a,b=sorted([lum(x),lum(y)]);return (b+.05)/(a+.05)
reports=[];shapes=set()
for rec in data['records']:
 assert set(rec['icons'])=={'color','dark','light','mono','micro'}
 r={'id':rec['id'],'orc_id':rec['orc_id'],'variants':{},'rasters':{},'contrast':{'dark':ratio(rec['dark_foreground'],'#29323D'),'light':ratio(rec['light_foreground'],'#F0F2F4')}}
 assert min(r['contrast'].values())>=4.5
 for variant,path in rec['icons'].items():
  p=Path(path[6:]);xml=ET.parse(p);assert xml.getroot().attrib['viewBox']=='0 0 64 64'
  assert all(not any(k.endswith('href') for k in n.attrib) and n.tag.split('}')[-1] not in ('script','filter','image','text') for n in xml.iter())
  r['variants'][variant]={'path':str(p),'sha256':sha(p)}
 name='affinity_'+rec['id'].lower()
 mono=Image.open(out/(name+'_mono.png')).convert('RGBA')
 mono_hash=hashlib.sha256(mono.getchannel('A').tobytes()).hexdigest();assert mono_hash not in shapes;shapes.add(mono_hash)
 for size in (16,24,32,48,64,128,256):
  p=out/'raster'/str(size)/(name+'.png');im=Image.open(p).convert('RGBA');a=im.getchannel('A');assert im.size==(size,size) and a.getextrema()[0]==0 and a.getextrema()[1]>=180 and a.getbbox()!=None
  x0,y0,x1,y1=a.getbbox();assert x0>=0 and y0>=0 and x1<=size and y1<=size
  r['rasters'][str(size)]={'sha256':sha(p),'alpha_bounds':[x0,y0,x1,y1]}
 reports.append(r)
# Full-strength linear-RGB approximation matrices for color perception simulations.
# Visual diagnostic, not medical/clinical proof or screen-reader certification.
transforms={
 'grayscale':np.asarray([[.2126,.7152,.0722]]*3),
 'protanopia':np.asarray([[.152286,1.052583,-.204868],[.114503,.786281,.099216],[-.003882,-.048116,1.051998]]),
 'deuteranopia':np.asarray([[.367322,.860646,-.227968],[.280085,.672501,.047413],[-.011820,.042940,.968881]]),
 'tritanopia':np.asarray([[1.255528,-.076749,-.178779],[-.078411,.930809,.147602],[.004733,.691367,.303900]])}
im=Image.open(out/'ORC-labeled.png').convert('RGB');v=np.asarray(im)/255
linear=np.where(v<=.04045,v/12.92,((v+.055)/1.055)**2.4)
for name,m in transforms.items():
 mapped=np.clip(linear@m.T,0,1);encoded=np.where(mapped<=.0031308,mapped*12.92,1.055*mapped**(1/2.4)-.055)
 Image.fromarray(np.round(encoded*255).astype('uint8')).save(out/('ORC-'+name+'.png'))
(out/'asset-qualification.json').write_text(json.dumps({'canonical_count':15,'svg_variants':75,'raster_exports':105,'distinct_monochrome_alpha_shapes':len(shapes),'records':reports,'notes':'Contrast for palette foregrounds is measured against specified neutral surfaces; color-vision proofs are visual approximations.'},indent=2)+'\n')
print('PASS 15 canonical glyphs; 75 SVG variants and 105 raster exports; distinct alpha silhouettes and contrast-safe foregrounds; 4 color-vision proofs')
