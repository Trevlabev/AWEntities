"""Original white-void Astral expedition; geometry and collision share authored cells.
No third-party artwork, textures, or music is included."""
import json, random, math, hashlib
from pathlib import Path
from PIL import Image, ImageDraw
root=Path(__file__).resolve().parents[1]
ref=root/'data/reference.json'; ap=root/'data/world-art-direction.json'
d=json.loads(ref.read_text()); profiles=json.loads(ap.read_text())
w,h=30,20; C=48
walk=[False]*(w*h)
# Each island is an intentional architectural stage with connecting bridges.
areas=[(12,15,17,18),(14,12,15,14),(10,8,19,11),(2,5,7,10),(8,8,9,9),(22,5,27,10),(20,8,21,9),(11,2,18,5),(14,6,15,7)]
for x,y,X,Y in areas:
 for yy in range(y,Y+1):
  for xx in range(x,X+1):walk[yy*w+xx]=True
def point(x,y,id,label,kind,asset,**extra):
 assert walk[y*w+x]
 return dict(x=x,y=y,id=id,label=label,kind=kind,asset=asset,**extra)
pts=[point(12,16,'astral-arrival','DISPLACED TRANSCRIPT','story','astral-transcript'),point(4,7,'astral-west','OBSERVATION PLINTH','terminal','astral-plinth'),point(25,7,'astral-east','RESONANCE PLINTH','terminal','astral-plinth'),point(13,3,'astral-terminus','UNASSIGNED GEOMETRY','terminal','astral-monolith'),point(6,9,'wild109','GLIMPH','wild','AWE-109-front',entity='AWE-109'),point(23,9,'wild110','PHANTAXIS','wild','AWE-110-front',entity='AWE-110'),point(18,10,'wild24astral','PORTALLAX','wild','AWE-024-front',entity='AWE-024')]
d['maps']['astral']=dict(name='Astral Plane / Unassigned Geometry',theme='anomaly',objective='Read both plinths, then approach the unassigned geometry.',width=w,height=h,tiles=[f'tile-archive-{(x+3*y)%4}' for y in range(h) for x in range(w)],walk=walk,doors=[dict(x=15,y=18,to='archive',tx=10,ty=3)],points=pts,obstacles=[])
archive=d['maps']['archive']
archive['doors']=[p for p in archive['doors'] if p['to']!='astral']+[dict(x=10,y=2,to='astral',tx=15,ty=17,gate='astralAccess')]
archive['points']=[p for p in archive['points'] if p['id']!='astral-entry']+[dict(x=9,y=3,id='astral-entry',label='UNASSIGNED OBJECT',kind='terminal',asset='astral-transcript')]
d['environmentStories']['astral-arrival']=dict(id='astral-arrival',map='astral',x=12,y=16,title='Displaced transcript',asset='astral-transcript',text='A page hangs over the edge of a surface with no underside. It records two statements in different voices: OBSERVATION IS NOT OWNERSHIP. DEPARTURE IS NOT DELETION. There is no recorded speaker.')
profiles['astral']=dict(label='',ink='#b8aa80',tint='#c9bd93',walls=[],dressing=[],zones=[["",3,6,4,4],["",23,6,4,4],["",12,2,6,4]],lights=[[4,7],[25,7],[14,4]],atmosphere='astral',battle='astral',floor='astral')
ref.write_text(json.dumps(d,ensure_ascii=False,separators=(',',':'))+'\n')
ap.write_text(json.dumps(profiles,ensure_ascii=False,indent=2)+'\n')
out=root/'assets/world/dressing'; out.mkdir(exist_ok=True); rng=random.Random(13119)
# Pure white horizon, deliberately sparse floating strata. Top surfaces are
# precisely aligned to traversable cells, projecting the underlying mask.
im=Image.new('RGB',(w*C,h*C),'#f1f1ed');p=ImageDraw.Draw(im)
for i in range(41):
 x=rng.randrange(0,w*C);y=rng.randrange(0,h*C);sz=rng.randrange(14,78)
 if walk[min(h-1,y//C)*w+min(w-1,x//C)]:continue
 p.polygon([(x,y),(x+sz,y-5),(x+sz+14,y+22),(x+14,y+28)],fill=(214,217,214))
 p.polygon([(x+14,y+28),(x+sz+14,y+22),(x+sz+14,y+58),(x+14,y+63)],fill=(194,201,201))
# Draw underside faces on all exposed lower/right edges before tops.
for y in range(h):
 for x in range(w):
  if not walk[y*w+x]:continue
  X=x*C;Y=y*C
  if y==h-1 or not walk[(y+1)*w+x]:
   depth=28+((x//3+y)%3)*12
   p.polygon([(X,Y+C),(X+C,Y+C),(X+C,Y+C+depth),(X,Y+C+depth+10)],fill='#202a30')
   p.line([(X,Y+C+2),(X+C,Y+C+2)],fill='#8f7950',width=2)
  if x==w-1 or not walk[y*w+x+1]:
   p.polygon([(X+C,Y),(X+C+9,Y+10),(X+C+9,Y+C+16),(X+C,Y+C)],fill='#29373b')
# Black slab surfaces with restrained veins of tarnished gold;
# varied slab groupings rather than checkerboard.
for y in range(h):
 for x in range(w):
  if not walk[y*w+x]:continue
  X=x*C;Y=y*C;v=rng.randrange(-9,10)
  col=(44+v,55+v,59+v)
  p.rectangle((X,Y,X+C-1,Y+C-1),fill=col)
  # Smooth broad bevel highlights and fine mineral grain calibrated to the
  # 48px source cell, keeping walkable faces unmistakably distinct.
  for yy in range(Y+1,Y+C-1):
   for xx in range(X+1,X+C-1):
    g=rng.gauss(0,2.8)+2.0*math.sin(xx*.12+yy*.08)+1.8*math.cos(yy*.15)
    p.point((xx,yy),fill=tuple(max(0,min(255,int(vv+g))) for vv in col))
  for j in range(12):
   a=X+rng.randrange(2,C-2);b=Y+rng.randrange(2,C-2)
   if rng.random()<.35:p.point((a,b),fill=(143+rng.randrange(34),115+rng.randrange(27),64+rng.randrange(24)))
  p.line((X+1,Y+1,X+C-2,Y+1),fill='#697476',width=1)
  p.line((X,Y,X+C-1,Y),fill='#657075',width=1)
  p.line((X,Y,X,Y+C-1),fill='#28363a',width=1)
  for j in range(25):
   a=X+rng.randrange(C);b=Y+rng.randrange(C);shade=rng.randrange(25,72);p.point((a,b),fill=(shade,shade+9,shade+12))
  if rng.random()<.59:
   a=X+rng.randrange(4,26);b=Y+rng.randrange(6,33);verts=[(a,b)]
   for j in range(4):
    a=min(X+C-3,a+rng.randrange(2,8));b=max(Y+2,min(Y+C-3,b+rng.randrange(-6,8)));verts.append((a,b))
   p.line(verts,fill='#9e8751',width=1)
# Three original monumental structures off walkable surfaces; no fake collision.
def column(x,y,k):
 X=x*C;Y=y*C
 p.polygon([(X,Y),(X+47,Y-12*k),(X+71,Y+5),(X+21,Y+17)],fill='#39464d')
 p.polygon([(X,Y),(X+21,Y+17),(X+21,Y+78),(X,Y+56)],fill='#1c282e')
 p.polygon([(X+21,Y+17),(X+71,Y+5),(X+71,Y+61),(X+21,Y+78)],fill='#26373c')
 p.line((X+21,Y+17,X+71,Y+5),fill='#bd9c58',width=2)
 for j in range(32):
  xx=X+23+rng.randrange(45);yy=Y+19+rng.randrange(39)
  if yy<Y+64-(xx-X-20)*.25:
   p.point((xx,yy),fill=(83+rng.randrange(38),76+rng.randrange(32),46+rng.randrange(22)))
for x,y,k in [(4,3,3),(6,3,2),(24,3,3),(26,4,2),(10,0,2),(19,0,3),(20,1,1)]:column(x,y,k)
# Prominent central mark and concentric plinth surroundings. Geometry is static art.
for x,y in [(4,7),(25,7),(13,3)]:
 X=x*C+C//2;Y=y*C+C//2
 p.rectangle((X-19,Y-19,X+19,Y+19),outline='#b8a16e',width=2)
 p.rectangle((X-11,Y-11,X+11,Y+11),outline='#656e67',width=1)
# Ensure the white abyss is legible at every camera position.
# Derive a stone material only from the original generated AWEntities arena
# master, not from any external reference artwork. All geometry remains authored.
master=root/'production/source-masters/astral/arena-original.png'
if master.exists():
 src=Image.open(master).convert('RGB')
 tex=src.crop((int(src.width*.12),int(src.height*.78),int(src.width*.82),int(src.height*.98))).resize((456,144),Image.Resampling.LANCZOS)
 for y in range(h):
  for x in range(w):
   if not walk[y*w+x]:continue
   X=x*C;Y=y*C;tx=(x*59+y*17)%408;ty=(y*39+x*13)%96
   geom=im.crop((X+1,Y+1,X+C-1,Y+C-1))
   surface=tex.crop((tx,ty,tx+C-2,ty+C-2))
   im.paste(Image.blend(geom,surface,.62),(X+1,Y+1))
im.save(out/'floor-astral.webp','WEBP',lossless=True,method=6)
# An original perspective combat plate combining slabs and deep void, no source images.
arena=Image.new('RGB',(960,576),'#efefec');a=ImageDraw.Draw(arena)
for x,y,hh,ww in [(90,36,165,80),(208,67,113,75),(740,0,178,86),(850,50,132,64)]:
 a.polygon([(x,y),(x+ww,y+12),(x+ww,y+hh),(x,y+hh-12)],fill='#3b474c')
 a.polygon([(x+ww,y+12),(x+ww+35,y-11),(x+ww+35,y+hh-23),(x+ww,y+hh)],fill='#29363c')
 a.line((x,y+hh-12,x+ww,y+hh),fill='#b39a61',width=3)
a.polygon([(45,275),(560,165),(945,267),(778,385),(0,422)],fill='#4b575a')
a.polygon([(0,422),(778,385),(945,267),(945,327),(778,443),(0,490)],fill='#202b31')
for i in range(21):
 x=rng.randrange(40,830);y=rng.randrange(285,383)
 a.line([(x,y),(x+14,y-6),(x+26,y-4),(x+44,y-12)],fill='#a18a59',width=2)
a.polygon([(0,490),(778,443),(960,380),(960,576),(0,576)],fill='#e8e9e6')
if master.exists():
 arena=Image.open(master).convert('RGB').resize((960,576),Image.Resampling.LANCZOS)
arena.save(root/'assets/encounter/arenas/battle-astral.webp','WEBP',quality=92,method=6)
# Original prop sources.
svg={
'astral-plinth':'<path fill="#19282d" stroke="#b19a60" stroke-width="2" d="M12 42 39 29 66 42 66 66 39 81 12 66Z"/><path fill="#42535a" d="M12 42 39 29 66 42 39 55Z"/><path fill="#69787b" d="M27 36 39 19 54 36 39 45Z"/><path fill="#c5ae73" d="M39 19 54 36 39 45Z"/><path stroke="#d5b978" stroke-width="2" d="M39 55v24"/>',
'astral-transcript':'<path fill="#27373d" stroke="#ac955f" stroke-width="2" d="M17 66 23 23 54 12 65 25 59 69 31 82Z"/><path fill="#e0dfc9" d="M25 28 52 19 55 59 31 70Z"/><path stroke="#6b7068" stroke-width="2.5" d="m31 34 15-5m-15 12 16-5m-16 12 18-6m-16 13 12-4"/>',
'astral-monolith':'<path fill="#17252c" stroke="#54656a" stroke-width="2" d="M9 19 37 10 66 22 51 68 27 78Z"/><path fill="#333f43" d="M9 19 37 10 42 46 27 78Z"/><path fill="#536166" d="M37 10 66 22 51 68 42 46Z"/><path stroke="#b79b58" stroke-width="2" fill="none" d="m37 10 5 36-15 32m15-32 24-24"/>'
}
for name,body in svg.items():(out/(name+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 80 90">'+body+'</svg>')
# Original geometric fauna, an indirect-observation lineage. Front and rear
# are distinct authored views, transparent alpha, not mirrored exports.
def creature(id,kind,back):
 z=Image.new('RGBA',(256,256));q=ImageDraw.Draw(z)
 if kind==0:
  # Glimph: weightless black mineral tadpole with brass orbital fragments.
  q.ellipse((54,72,202,202),fill='#172b32',outline='#0c1a20',width=5)
  q.polygon([(55,108),(83,63),(127,40),(177,75),(205,112),(164,135),(103,140)],fill='#43545d',outline='#14252c',width=4)
  q.polygon([(70,96),(123,50),(116,116),(54,128)],fill='#63737b')
  q.polygon([(125,51),(178,77),(168,114),(116,116)],fill='#283e48')
  q.arc((26,28,226,228),200,344,fill='#c9aa63',width=7);q.arc((27,26,229,229),23,145,fill='#a58848',width=6)
  if not back:
   q.ellipse((103,113,164,165),fill='#ded8aa',outline='#101d23',width=4);q.ellipse((128,120,150,154),fill='#263c44');q.ellipse((132,124,139,133),fill='#fff9e3')
  else:q.polygon([(100,115),(130,91),(172,122),(135,157)],fill='#69777d',outline='#a98c54',width=3)
  q.polygon([(76,181),(28,218),(104,203),(131,227),(163,205),(226,219),(187,181)],fill='#233943',outline='#14252c',width=4)
 else:
  # Phantaxis: asymmetric floating optical prism, deep layered mineral faces.
  q.polygon([(15,92),(67,52),(105,77),(128,25),(156,70),(221,55),(242,100),(198,154),(218,204),(150,192),(128,233),(94,193),(37,210),(59,151)],fill='#25373e',outline='#14242b',width=5)
  for poly,col in [([(15,92),(67,52),(105,77),(59,151)],'#58696e'), ([(128,25),(156,70),(128,114),(105,77)],'#819092'), ([(156,70),(221,55),(242,100),(198,154)],'#3e5059'), ([(59,151),(94,193),(128,114),(105,77)],'#6e7879'), ([(128,114),(198,154),(150,192),(128,233)],'#40565d')]:
   q.polygon(poly,fill=col,outline='#8a794f',width=2)
  q.polygon([(85,114),(128,80),(176,115),(128,159)],fill='#1a2d35',outline='#c9ae6e',width=5)
  if not back:q.polygon([(102,114),(128,99),(155,113),(129,137)],fill='#e8dcb3');q.ellipse((120,104,138,128),fill='#26363b')
  else:q.polygon([(107,112),(128,98),(155,114),(128,139)],fill='#8c947f',outline='#c6b276',width=2)
  q.line([(20,95),(67,52),(105,77),(128,25),(156,70),(221,55)],fill='#d2b16c',width=4)
 path=root/'assets/sprites'/f'{id}-{"back" if back else "front"}.png';z.save(path)
 if not back:
  z.thumbnail((48,48));z.save(root/'assets/sprites'/f'{id}-icon.png')
for id,kind in [('AWE-109',0),('AWE-110',1)]:
 for back in (False,True):creature(id,kind,back)
# Use selected original illustration master when available. Preserve distinct
# front/rear plates and normalize both to a shared visual scale.
sheet=root/'production/source-masters/astral/creature-sheet-original.png'
if sheet.exists():
 original=Image.open(sheet).convert('RGBA')
 width,height=original.size; split=503 if height==1199 else round(height*.42)
 for id,top,bottom in [('AWE-109',0,split),('AWE-110',split,height)]:
  views=[]
  for left,right in [(0,width//2),(width//2,width)]:
   cell=original.crop((left,top,right,bottom))
   alpha=cell.getchannel('A');alpha=alpha.point(lambda a:0 if a<24 else a)
   cell.putalpha(alpha);bb=alpha.getbbox()
   assert bb is not None and bb[2]-bb[0]>80 and bb[3]-bb[1]>80
   views.append(cell.crop(bb))
  scale=232/max(max(im.size) for im in views)
  for view,cell in zip(['front','back'],views):
   cell=cell.resize((round(cell.width*scale),round(cell.height*scale)),Image.Resampling.LANCZOS)
   frame=Image.new('RGBA',(256,256));frame.alpha_composite(cell,((256-cell.width)//2,244-cell.height))
   frame.save(root/'assets/sprites'/f'{id}-{view}.png')
   if view=='front':
    icon=Image.new('RGBA',(48,48));cell.thumbnail((44,44),Image.Resampling.LANCZOS);icon.alpha_composite(cell,((48-cell.width)//2,46-cell.height));icon.save(root/'assets/sprites'/f'{id}-icon.png')
assets=[out/'floor-astral.webp' ,root/'assets/encounter/arenas/battle-astral.webp']+[out/(n+'.svg') for n in svg]+[root/'assets/sprites'/f'{i}-{view}.png' for i in ['AWE-109','AWE-110'] for view in ['front','back','icon']]
(root/'data/astral-asset-manifest.json').write_text(json.dumps([{'path':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'provenance':'original artwork authored by author_astral_expedition.py and original generated masters in production/source-masters/astral; public visual references only, no copied external pixels'} for p in assets],indent=2)+'\n')
print('Astral Plane expedition: authored '+str(sum(walk))+' walk cells, original platforms, battle arena, three props, two new creature families with front/rear/icons.')
