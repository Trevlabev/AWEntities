"""First-party authored material and cutaway architecture for the canonical interior maps.
No external inputs. Logical room dimensions 480x288, authored at 2px/logical unit.
Materials describe the actual room purpose; walk masks are never edited."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, hashlib, json
root=Path(__file__).resolve().parents[1]; out=root/'assets/world/dressing'
W,H=960,576
yy,xx=np.mgrid[:H,:W]; manifest=[]
maps=json.loads((root/'data/reference.json').read_text())['maps']
def col(c,d):
 return tuple(int(np.clip(v+d,0,255)) for v in c)
def save(im,name,seed,kind):
 p=out/name; im.save(p,lossless=True,method=6) if p.suffix=='.webp' else im.save(p,optimize=True)
 manifest.append({'asset':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'seed':seed,'type':kind,'source':'production/author_ordinary_interiors.py','rights':'first-party original GreenKappa Labs procedural source'})
def base_material(base,kind,seed):
 rng=np.random.default_rng(seed)
 dust=rng.normal(0,.9,(H,W)); v=np.zeros((H,W))
 if kind=='wood':
  for y in range(0,H,22):
   x=-((y*13)%156)
   while x<W:
    length=int(rng.integers(104,246)); l=max(0,x); r=min(W,x+length)
    v[y:y+22,l:r]+=rng.uniform(-5,5)
    v[y+20:y+22,l:r]-=11
    if x>=0:v[y:y+20,x:x+2]-=8
    x+=length
  v+=np.sin(xx*.08+yy*.29+np.sin(xx*.013)*2)*1.2+np.sin(yy*1.7+xx*.025)*.75
 elif kind in ['stone','tile','terrazzo']:
  sx,sy=(72,48) if kind=='stone' else (48,48) if kind=='tile' else (96,96)
  for y in range(0,H,sy):
   for x in range(0,W,sx):
    v[y:y+sy,x:x+sx]+=rng.uniform(-2.5,2.5)
  v[(xx%sx<=1)|(yy%sy<=1)]-=8
  v[(xx%sx==2)|(yy%sy==2)]+=3
  # Small aggregate specks at room scale instead of oversized rocks.
  if kind=='terrazzo':
   n=rng.random((H,W));v[n<.036]+=10;v[n>.962]-=8
  if kind=='stone':v+=np.sin(xx*.021+yy*.057)*1.3+np.sin(xx*.061-yy*.021)*.9
 elif kind=='weave':
  v+=((xx+yy)%4)*.7 + np.sin(xx*.062)*1.3
 else:
  v+=np.sin(xx*.014+yy*.019)*1.7
  v[(xx%144==0)|(yy%144==0)]-=4
 return np.clip(np.array(base)[None,None,:]+(v+dust)[:,:,None],0,255).astype('uint8')
def rect(d,box,c,outline=None,width=1):
 d.rectangle(tuple(round(v*2) for v in box),fill=c,outline=outline,width=width*2)
def lines(d,coords,c,w=1):d.line(tuple(round(v*2) for v in coords),fill=c,width=w*2)
def mat(d,box,c,style):
 x,y,x1,y1=box
 rect(d,(x-2,y-1,x1+2,y1+2),col(c,-25));rect(d,box,c)
 rect(d,(x+2,y+2,x1-2,y1-2),None,col(c,22))
 rect(d,(x+6,y+6,x1-6,y1-6),None,col(c,-13))
 if style=='motel':
  for j in range(int(y+10),int(y1-8),4):lines(d,(x+7,j,x1-7,j),col(c,3))
  for u in range(int(x+13),int(x1-12),18):
   for v in [y+5,y1-5]:
    d.polygon([(2*u,2*(v-2)),(2*(u+3),2*v),(2*u,2*(v+2)),(2*(u-3),2*v)],fill=col(c,28))
 elif style=='bureau':
  for u in range(int(x+10),int(x1-6),18):lines(d,(u,y+3,u+7,y+3),col(c,13))
 elif style=='utility':
  for u in range(int(x+8),int(x1-7),9):lines(d,(u,y+4,u+4,y+8),col(c,25))
def inlay(d,box,c):
 x,y,x1,y1=box
 rect(d,box,None,c);rect(d,(x+3,y+3,x1-3,y1-3),None,col(c,-14))
def plate(id,seed,base,kind):
 im=Image.fromarray(base_material(base,kind,seed))
 d=ImageDraw.Draw(im)
 # A room-specific floor plan: furnishings, central approach and service zones.
 if id=='reception':
  inlay(d,(37,58,443,237),(104,104,94));mat(d,(43,169,161,230),(57,65,64),'bureau')
  inlay(d,(151,75,241,121),(120,112,87))
 elif id=='orientation':
  mat(d,(81,123,388,229),(57,65,68),'bureau')
  inlay(d,(162,65,323,107),(102,108,101))
 elif id=='lab':
  for x in (132,252,372):
   inlay(d,(x-40,64,x+40,127),(89,114,109));rect(d,(x-35,119,x+35,125),(60,80,79))
  mat(d,(55,192,420,238),(55,72,70),'utility')
 elif id=='operations':
  # A broad linoleum runner connects the two actual side doors. Work bays
  # at the northern and southern consoles, with the briefing aisle left open.
  mat(d,(24,131,456,169),(57,68,68),'bureau')
  for box in [(61,58,157,112),(323,58,419,112),(157,201,228,243),(252,201,323,243)]:
   inlay(d,box,(106,113,106))
 elif id=='motel':
  mat(d,(41,120,157,186),(110,58,50),'motel')
  mat(d,(179,113,433,188),(102,54,48),'motel')
  mat(d,(160,232,312,259),(84,52,46),'motel')
 elif id=='hall':
  mat(d,(31,119,449,184),(100,49,45),'motel')
  for door in maps[id]['doors']:
   if int(door['y'])<=2:
    x=24*door['x']+12;rect(d,(x-13,58,x+13,75),(66,50,43));lines(d,(x-13,75,x+13,75),(131,102,74))
 elif id=='office':
  mat(d,(51,94,193,164),(70,77,65),'motel');mat(d,(285,94,414,164),(70,77,65),'motel')
 elif id=='service':
  mat(d,(47,135,433,163),(62,68,64),'utility')
  for v in (52,406):inlay(d,(v-12,72,v+12,120),(100,100,76))
 elif id=='relay':
  for x in (91,240,389):
   inlay(d,(x-50,130,x+50,225),(88,111,103))
  mat(d,(48,76,432,100),(48,65,64),'utility')
 elif id=='reservoir':
  mat(d,(35,130,445,164),(54,68,70),'utility')
  for x in (81,240,399):inlay(d,(x-49,63,x+49,115),(77,107,109))
 elif id=='archive':
  mat(d,(40,128,440,177),(82,66,50),'motel')
  inlay(d,(40,56,191,118),(105,92,68));inlay(d,(279,56,440,118),(105,92,68))
 elif id=='annex':
  mat(d,(39,132,441,177),(54,57,60),'bureau')
  for x in (95,240,385):inlay(d,(x-52,74,x+52,119),(111,99,81))
 # Subtle global directional light, edge contact shadows, partition foot shadows.
 shadow=Image.new('L',(W,H),0); sd=ImageDraw.Draw(shadow)
 sd.rectangle((0,0,W,88),fill=74); sd.rectangle((0,94,41,H),fill=33); sd.rectangle((W-41,94,W,H),fill=33);sd.rectangle((0,H-28,W,H),fill=35)
 for row in maps[id].get('reconstruction',[]):
  for x,y in row['cells']:sd.rectangle((x*48+8,y*48+8,x*48+48,y*48+47),fill=36)
 a=np.asarray(im).astype(float); shade=np.asarray(shadow.filter(ImageFilter.GaussianBlur(8)))/255.0
 lights=np.zeros((H,W))
 for x,y in [(220,165),(740,165),(480,410)]:
  lights+=6*np.exp(-((xx-x)**2/(2*150**2)+(yy-y)**2/(2*85**2)))
 a=a*(1-shade[:,:,None])+lights[:,:,None]
 im=Image.fromarray(np.clip(a,0,255).astype('uint8'))
 save(im,'interior-'+id+'.webp',seed,'room material plate')
profiles=[
 ('reception',101,(104,110,108),'stone'),('orientation',102,(91,97,96),'terrazzo'),
 ('lab',103,(76,90,89),'epoxy'),('operations',104,(92,101,99),'terrazzo'),
 ('motel',105,(105,76,54),'wood'),('hall',106,(83,65,52),'wood'),
 ('office',107,(87,69,54),'wood'),('service',108,(79,85,81),'tile'),
 ('relay',109,(69,85,85),'epoxy'),('reservoir',110,(69,79,80),'tile'),
 ('archive',111,(85,75,62),'wood'),('annex',112,(70,72,75),'stone')]
for p in profiles:plate(*p)
# Wide cutaway side-entry: the side facing the viewer is omitted; entrance floor
# joins the cutaway edge. The center remains opaque for canonical click targeting.
# Width 72 logical, aligned to the exact side door tile (x=1 or x=18).
for family in ['bureau','motel']:
 warm=family=='motel'
 trim=(133,103,72) if warm else (110,128,126)
 top=(88,62,46) if warm else (62,78,82)
 jamb=(61,46,39) if warm else (40,55,60)
 metal=(169,132,84) if warm else (128,143,138)
 for state in ['open','secured']:
  im=Image.new('RGBA',(144,82));d=ImageDraw.Draw(im)
  # The cutaway side wall has an actual rectangular aperture. Shadows fade
  # into the floor instead of depicting a giant directional icon.
  for x in range(0,112):
   fade=max(0,1-x/112)
   shade=int(140*fade*fade)
   d.line((x,30,x,81),fill=(24,25,24,shade))
  # Receding opening and narrow sill; only the wall ends have visible depth.
  d.polygon([(0,29),(26,29),(46,42),(46,78),(0,78)],fill=(31,29,27,255) if warm else (28,38,41,255))
  d.polygon([(0,59),(46,58),(88,64),(88,75),(46,81),(0,81)],fill=(*top,255))
  d.line((0,61,46,60,88,65),fill=(*trim,255),width=2)
  d.line((0,80,46,80,88,75),fill=(*col(top,-18),255),width=2)
  # Upper cut wall and lintel, matching the side wall's actual bounds.
  d.polygon([(0,0),(35,0),(48,11),(35,29),(0,29)],fill=(*jamb,255))
  d.polygon([(0,0),(35,0),(48,11),(13,11)],fill=(*trim,255))
  d.polygon([(35,0),(48,11),(48,30),(35,29)],fill=(*top,255))
  d.line((0,2,34,2,46,11),fill=(*metal,255),width=2)
  d.polygon([(0,29),(26,29),(26,64),(0,70)],fill=(*col(jamb,-9),255))
  d.line((26,29,26,64),fill=(*trim,255),width=3)
  if state=='secured':
   d.polygon([(28,30),(49,39),(49,66),(28,69)],fill=(*top,255))
   d.line((35,33,35,68),fill=(*trim,255),width=2)
   d.rectangle((42,49,45,54),fill=(194,91,72,255))
  else:
   d.line((49,39,49,61),fill=(*trim,255),width=2)
   d.line((48,40,70,47),fill=(*col(top,16),255),width=1)
  # Tiny surface grain kept within the solid face.
  for y in range(13,27,4):d.line((2,y,32,y),fill=(*col(jamb,5),255),width=1)
  # Center pixel remains part of the real passage floor.
  d.line((62,62,85,64),fill=(*trim,255),width=1)
  save(im,f'cutaway-{family}-west-{state}.png',0,'wall integrated portal')
  save(im.transpose(Image.Transpose.FLIP_LEFT_RIGHT),f'cutaway-{family}-east-{state}.png',0,'wall integrated portal')
# Rear-wall recess and front cutaway sill. No new destinations.
for family in ['bureau','motel']:
 warm=family=='motel';frame=(122,92,65) if warm else (99,119,120)
 face=(83,60,46) if warm else (58,72,76);dark=(40,32,29) if warm else (31,43,47)
 metal=(167,132,87) if warm else (139,156,155)
 for state in ['open','secured']:
  im=Image.new('RGBA',(80,100));d=ImageDraw.Draw(im)
  d.rectangle((2,1,77,77),fill=(*dark,255))
  d.rectangle((3,2,76,15),fill=(*frame,255))
  d.rectangle((7,15,19,78),fill=(*frame,255));d.rectangle((61,15,73,78),fill=(*frame,255))
  d.line((7,4,72,4),fill=(*metal,255),width=2)
  d.line((18,17,18,76),fill=(*metal,255),width=2);d.line((61,17,61,76),fill=(*metal,255),width=2)
  d.rectangle((21,17,59,76),fill=(*dark,255))
  if state=='open':
   d.polygon([(21,17),(39,25),(39,70),(21,76)],fill=(*face,255))
   d.line((37,26,37,69),fill=(*frame,255),width=2)
   d.rectangle((32,53,35,56),fill=(*metal,255))
   d.rectangle((40,67,59,77),fill=(*col(face,12),255))
  else:
   d.rectangle((22,17,59,76),fill=(*face,255))
   for y in [24,50]:d.rectangle((26,y,55,y+18),outline=(*frame,255),width=2)
   d.rectangle((52,54,56,57),fill=(191,74,61,255))
  d.polygon([(7,77),(73,77),(79,93),(1,93)],fill=(*face,255))
  d.line((7,78,73,78),fill=(*metal,255),width=2);d.line((3,92,77,92),fill=(*dark,255),width=2)
  save(im,f'recessed-{family}-north-{state}.png',0,'rear wall recessed portal')
  im=Image.new('RGBA',(88,96));d=ImageDraw.Draw(im)
  d.polygon([(8,0),(79,0),(79,96),(8,96)],fill=(*col(face,-12),220))
  for y in range(3,96,12):d.line((9,y,78,y),fill=(*col(face,-4),255),width=1)
  # An actual threshold leads into the front cutaway; readable at the HUD edge.
  d.rectangle((10,35,78,43),fill=(*frame,255));d.line((10,36,78,36),fill=(*metal,255),width=2)
  d.polygon([(0,41),(17,41),(17,95),(0,95)],fill=(*face,255))
  d.polygon([(71,41),(87,41),(87,95),(71,95)],fill=(*face,255))
  d.line((16,41,16,95),fill=(*metal,255),width=2);d.line((71,41,71,95),fill=(*metal,255),width=2)
  if state=='secured':
   d.rectangle((19,46,69,78),fill=(*dark,255))
   for x in range(23,69,9):d.line((x,47,x,78),fill=(*frame,255),width=3)
   d.rectangle((40,56,48,65),fill=(154,76,63,255))
  else:
   d.rectangle((19,80,69,95),fill=(*dark,255))
   d.line((19,79,69,79),fill=(*frame,255),width=2)
  save(im,f'recessed-{family}-south-{state}.png',0,'front cutaway portal')
for a in ['field-board-report','field-board-return-slip']:
 p=out/(a+'.svg');manifest.append({'asset':str(p.relative_to(root)),'source':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'type':'editable original case-board state note','rights':'first-party GreenKappa Labs'})
(root/'data/ordinary-interior-art-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print(len(manifest),'authored room material and integrated doorway assets')
