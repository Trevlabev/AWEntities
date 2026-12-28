"""First-party route composition. Reuses original GKL terrain and foliage, not third-party assets.
The existing grid/portal/point authority is unchanged. Physical props align to existing points.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageEnhance
import numpy as np, random, json, hashlib
root=Path(__file__).resolve().parents[1]; assets=root/'assets/world/dressing'; maps=json.loads((root/'data/reference.json').read_text())['maps']
rng=random.Random(72613)
fontpath=root/'assets/ui/fonts/BarlowCondensed-SemiBold.ttf'
if not fontpath.exists():fontpath=Path('/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf')
def font(s):return ImageFont.truetype(str(fontpath),s)
def src(name):return Image.open(assets/name).convert('RGBA')
def fit(im,w,h):
 im=im.crop(im.getbbox()); im.thumbnail((w,h),Image.Resampling.LANCZOS);return im
def paste(im,name,x,y,w,h):
 a=fit(src(name),w,h);im.alpha_composite(a,(round(x-a.width/2),round(y-a.height)));return a
def plate(im, xy, text, size, bg='#383d37', fg='#e0c9a4'):
 d=ImageDraw.Draw(im);x,y=xy;b=d.textbbox((0,0),text,font=font(size));w=b[2]+12;h=b[3]+5
 d.rounded_rectangle((x-w//2,y,x+w//2,y+h),radius=2,fill=bg,outline='#857b66',width=1);d.text((x-w//2+6,y+1),text,font=font(size),fill=fg)
def shadow(im,box): 
 s=Image.new('RGBA',im.size);ImageDraw.Draw(s).ellipse(box,fill=(8,17,19,135));im.alpha_composite(s.filter(ImageFilter.GaussianBlur(4)))
def save(im,k):im.save(assets/('routework-'+k+'.png'))
# Recover the original radio's material/detail and situate it in actual field equipment.
im=Image.new('RGBA',(164,154));shadow(im,(18,121,153,150))
paste(im,'forest-cable-reel.png',81,145,112,95)
paste(im,'chapter-carrier-radio.png',83,103,107,81)
d=ImageDraw.Draw(im);d.line((119,56,135,8),fill='#303d38',width=5);d.line((120,56,136,8),fill='#a0a08b',width=2);d.line((126,39,145,43),fill='#a0a08b',width=2);d.line((130,22,150,28),fill='#a0a08b',width=2)
d.line((45,101,41,133,24,137,12,130),fill='#252b28',width=4);d.line((45,101,41,133,24,137,12,130),fill='#707464',width=1)
plate(im,(78,111),'RECEIVER 06',11);save(im,'receiver')
# Marker plaque occupies real southern-bank survey point.
im=Image.new('RGBA',(142,119));shadow(im,(9,92,135,115));paste(im,'forest-basalt-outcrop.png',71,116,132,104)
d=ImageDraw.Draw(im);d.polygon([(36,41),(99,37),(104,67),(39,73)],fill='#555c50',outline='#c0b79b');d.line((39,43,97,39),fill='#ddd0ac',width=1);d.text((46,46),'MILE 00',font=font(16),fill='#e2c498')
for x,y in [(40,44),(96,41),(43,67),(100,63)]:d.ellipse((x,y,x+3,y+3),fill='#252e26')
save(im,'monument')
im=Image.new('RGBA',(151,139));shadow(im,(10,111,140,135));paste(im,'decor-survey-cache.png',78,132,138,125)
# Clipboard clipped to original survey case.
d=ImageDraw.Draw(im);d.polygon([(48,77),(86,72),(92,101),(53,109)],fill='#a29472',outline='#4c4438');d.polygon([(52,79),(83,75),(88,98),(55,105)],fill='#d7c6a6')
for i in range(3):d.line((57,85+6*i,80,81+6*i),fill='#665d4c',width=1)
d.line((68,78,72,102),fill='#8a553f',width=1);save(im,'survey')
im=Image.new('RGBA',(126,129));shadow(im,(9,102,118,124));paste(im,'decor-survey-sign.png',63,125,112,121)
plate(im,(64,52),'COUNTY 06',13);plate(im,(64,72),'MILE 00',13);save(im,'ledger')
# Original bridge from weathered wood detail: a plank deck with crossbeams, grain and handrails.
im=Image.new('RGBA',(96,288));d=ImageDraw.Draw(im)
for y in range(0,288,19):
 tone=rng.randrange(0,27);d.rectangle((8,y,87,min(y+17,287)),fill=(100+tone,77+tone,54+tone),outline='#323b35',width=2)
 for j in range(9):
  x=rng.randrange(10,72);yy=min(y+rng.randrange(2,17),287);d.line((x,yy,min(x+rng.randrange(4,22),85),yy),fill=(77+tone,59+tone,44+tone))
 for x in (14,81):d.ellipse((x-1,y+4,x+2,y+7),fill='#222c2c')
for x in [4,89]:
 d.rectangle((x,0,x+5,287),fill='#5e5747',outline='#313c37',width=1)
 for y in range(3,288,45):d.rectangle((x-3,y,x+8,min(y+8,287)),fill='#857657',outline='#312e28')
save(im,'bridge')
# Ground painting at original 2x map resolution. Organic paths over real passable
# routes, forest margins and localized river texture, not additional collision.
def route_plate(id):
 m=maps[id];im=src('reconstructed-'+id+'.webp');w,h=im.size
 rr=random.Random(1977 if id=='road' else 1978)
 over=Image.new('RGBA',im.size);d=ImageDraw.Draw(over)
 def lane(seq,width,col,blur=3):
  lay=Image.new('RGBA',im.size);ld=ImageDraw.Draw(lay);pts=[(round(x*48+24),round(y*48+24)) for x,y in seq];ld.line(pts,fill=col,width=width,joint='curve')
  for x,y in pts:ld.ellipse((x-width//2,y-width//2,x+width//2,y+width//2),fill=col)
  over.alpha_composite(lay.filter(ImageFilter.GaussianBlur(blur)))
 if id=='road':
  # A coherent forecourt winding from actual lodge path to receiver turnout.
  lane([(18,6),(19,5),(21,5),(23,5),(25,6),(27,7),(29,7)],85,(103,94,73,115),7)
  lane([(27,7),(26,9),(26,11),(24,12)],52,(131,113,79,75),5)
  lane([(12,15),(13,17),(17,18),(21,18),(24,18),(27,18),(28,17)],80,(123,107,76,104),8)
  # River: grounded irregular banks, glint and stones; explicit actual deck retained.
  for y0,sign in [(13*48,-1),(16*48,1)]:
   for i in range(170):
    x=rr.randrange(w);y=y0+sign*rr.randrange(0,14)
    if 11*48<x<14*48 or 25*48-15<x<26*48+15:continue
    d.ellipse((x,y,x+rr.randint(2,9),y+rr.randint(1,4)),fill=(101,112,97,rr.randint(50,130)))
  for i in range(320):
   x=rr.randrange(w);y=rr.randrange(13*48+10,16*48-9)
   if 11*48<x<14*48:continue
   dx=rr.randrange(5,37);dy=rr.randrange(-1,2);d.line((x,y,min(w-1,x+dx),y+dy),fill=(123,166,165,rr.randint(14,55)),width=rr.choice([1,1,2]))
  # Damp parking markings, leaf drift at actual cabin arrival and bridge shoulders.
  lane([(5,7),(7,7),(8,8)],39,(123,107,77,75),4)
 else:
  # Distinct forestry trail rather than rectangular construction lot; connect actual
  # technician, survey cabin, legacy survey and return. Existing path stays open.
  lane([(10,9),(9,7),(8,6),(5,5)],63,(132,110,70,108),6)
  lane([(10,9),(12,8),(12,6),(15,5),(18,6),(22,7)],56,(149,123,86,110),7)
  lane([(18,6),(19,8),(19,12),(21,14),(24,15),(25,13),(25,10)],70,(125,109,76,110),8)
  lane([(10,9),(11,12),(12,15),(17,15),(21,15),(24,15)],62,(119,100,68,90),8)
 # Subtle fine anonymous ground vegetation and leaf litter along existing blocked
 # footprints, never new obstacle silhouettes on the walk mask.
 for y in range(2,m['height']-1):
  for x in range(1,m['width']-1):
   if m['walk'][y*m['width']+x] or 'water' in m['tiles'][y*m['width']+x]:continue
   for j in range(11):
    xx=x*48+rr.randint(0,47);yy=y*48+rr.randint(0,47)
    d.ellipse((xx,yy,xx+rr.randint(2,7),yy+rr.randint(1,4)),fill=(116,105,64,rr.randint(20,73)))
 im=Image.alpha_composite(im,over);im.convert('RGB').save(assets/('routework-'+id+'.webp'),quality=94,method=6)
for id in ('road','clearing'):route_plate(id)
files=sorted(assets.glob('routework-*'));(root/'data/routework-art-manifest.json').write_text(json.dumps({'authority':'presentation of existing map and two canonical crossings; no independent truth','assets':[{'file':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'dimensions':Image.open(p).size,'source':'original GreenKappa art and hand-authored procedural composition, production/author_living_routes.py'} for p in files]},indent=2)+'\n')
