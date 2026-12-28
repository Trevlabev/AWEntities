"""Reproducible first-party environment plates, shaped by canonical walk masks."""
import json, math, random, hashlib
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/world/dressing'
maps=json.loads((ROOT/'data/reference.json').read_text())['maps']
S=48
def noise(w,h,base,seed,amount=9):
 r=np.random.default_rng(seed); a=r.normal(0,amount,(h,w,1)); b=np.array(base).reshape(1,1,3)
 return Image.fromarray(np.clip(a+b,0,255).astype('uint8'),'RGB')
def mask(m):
 out=Image.new('L',(m['width']*S,m['height']*S));d=ImageDraw.Draw(out)
 for y in range(m['height']):
  for x in range(m['width']):
   if m['walk'][y*m['width']+x]:d.rectangle((x*S,y*S,(x+1)*S-1,(y+1)*S-1),fill=255)
 return out
def plate(key,n):
 m=maps[key];w,h=m['width']*S,m['height']*S;mk=mask(m);rng=random.Random(481+n)
 astral=key.startswith('astral'); light=key=='astral_approach'
 if astral:
  im=noise(w,h,(224,224,214),n,3).convert('RGBA')
  cloud=Image.new('RGBA',(w,h));d=ImageDraw.Draw(cloud)
  for _ in range(45):
   x,y=rng.randrange(w),rng.randrange(h);r=rng.randrange(50,230);d.ellipse((x-r,y-r,x+r,y+r),fill=(150,151,146,rng.randint(9,27)))
  im=Image.alpha_composite(im,cloud.filter(ImageFilter.GaussianBlur(60)))
  for off in range(45,0,-3):
   shifted=Image.new('L',(w,h));shifted.paste(mk,(0,off));im.paste((56+off//4,57+off//4,54+off//4,255),(0,0,w,h),shifted)
  floor=noise(w,h,(77,82,78) if light else (42,47,48),n+50,5).convert('RGBA');d=ImageDraw.Draw(floor)
  for y in range(0,h,96):
   for x in range(-48,w,96):
    a=x+(48 if (y//96)%2 else 0);d.rectangle((a,y,a+94,y+94),outline=(93,98,90) if light else (57,62,60),width=2)
  contour=mk.filter(ImageFilter.MinFilter(9)); edge=np.asarray(mk,dtype=int)-np.asarray(contour,dtype=int); floor.paste((177,151,91,255),(0,0,w,h),Image.fromarray(edge.astype('uint8')))
  cx,cy=w//2,(7*S if not light else 18*S)
  for r in [76,118,156]:
   d.ellipse((cx-r,cy-r,cx+r,cy+r),outline=(151,131,85),width=3)
  d.line((cx,0,cx,h),fill=(105,100,76),width=3)
  im.paste(floor,(0,0),mk)
 else:
  street=key=='dark_street';station=key=='dark_station';platform=key=='dark_platform'
  bg=(19,26,32) if street or platform else (30,37,39)
  im=noise(w,h,bg,n,5).convert('RGBA');d=ImageDraw.Draw(im)
  if street:
   for bx in [0,5,10,19,24,29]:
    x=bx*S; y=25 if bx%2 else 65
    d.rectangle((x,y,x+4*S-7,6*S),fill=(34,35,41),outline=(70,59,52),width=3)
    d.rectangle((x+7,y+9,x+4*S-15,y+70),fill=(53,51,46))
    for yy in range(y+80,6*S,26):d.line((x+3,yy,x+4*S-10,yy),fill=(70,58,52),width=2)
    for xx in range(x+14,x+4*S-20,48):
     d.rectangle((xx,6*S-58,xx+31,6*S-15),fill=(24,27,31),outline=(98,81,57),width=3)
     if rng.random()<.6:d.rectangle((xx+5,6*S-53,xx+25,6*S-20),fill=(128,97,49))
  elif platform:
   for y in [3*S,5*S]:
    for x in range(0,w,46):d.rectangle((x,y-21,x+25,y+48),fill=(64,48,40))
    for dy in [0,32]:d.line((0,y+dy,w,y+dy),fill=(108,115,116),width=7)
  else:
   for x in range(0,w,2*S):
    d.rectangle((x,0,x+2*S-4,3*S),fill=(57,51,45),outline=(91,75,58),width=2)
    d.rectangle((x+14,18,x+2*S-18,2*S),fill=(20,26,30),outline=(112,87,53),width=3)
  base=(48,52,55) if street else (70,62,53) if station else (62,66,69) if platform else (66,84,82)
  floor=noise(w,h,base,n+77,7).convert('RGBA');d=ImageDraw.Draw(floor)
  if street:
   for x in [4*S,11*S,22*S,29*S]:
    d.line((x,7*S,x,19*S),fill=(100,105,102),width=3)
   for y in range(8*S,21*S,2*S):d.line((16*S,y,16*S,y+45),fill=(131,116,86),width=4)
   for _ in range(200):
    x,y=rng.randrange(w),rng.randrange(h);d.ellipse((x,y,x+rng.randrange(10,70),y+rng.randrange(2,7)),fill=(58,65,72))
  else:
   step=48 if station else 96
   for y in range(0,h,step):
    for x in range(0,w,step):
     d.rectangle((x,y,x+step-2,y+step-2),outline=(91,84,70) if station else (89,101,100),width=2)
   if platform:d.line((0,7*S+8,w,7*S+8),fill=(208,159,80),width=7)
   if key=='expedition':
    for x,col in [(6*S,(184,180,136)),(18*S,(113,98,135))]:
     for r in [92,74,52]:d.ellipse((x-r,5*S-r,x+r,5*S+r),outline=col,width=4)
  irr=mk.filter(ImageFilter.MinFilter(7));edge=np.asarray(mk,dtype=int)-np.asarray(irr,dtype=int);floor.paste((115,108,87,255),(0,0,w,h),Image.fromarray(edge.astype('uint8')))
  im.paste(floor,(0,0),mk)
  glow=Image.new('RGBA',(w,h));d=ImageDraw.Draw(glow)
  for x,y in [(p['x']*S+S//2,p['y']*S+S//2) for p in m['points'] if p['kind']!='wild']:
   d.ellipse((x-90,y-65,x+90,y+65),fill=(229,173,88,42) if key.startswith('dark') else (120,207,185,39))
  im=Image.alpha_composite(im,glow.filter(ImageFilter.GaussianBlur(34)))
 im.convert('RGB').save(OUT/('floor-'+key.replace('_','-')+'.webp'),quality=89,method=5)
for i,k in enumerate(['expedition','astral_approach','astral_vault','dark_street','dark_station','dark_platform']):plate(k,i)
# Small readable, individually-designed props anchored at their actual field points.
shapes={
 'realm-astral-array':'<path d="M14 104 L32 17 64 2 96 17 114 104 94 122 34 122Z" fill="#68716c" stroke="#c2ab72" stroke-width="5"/><ellipse cx="64" cy="65" rx="35" ry="48" fill="url(#glow)" stroke="#e9ddaf" stroke-width="6"/><path d="M64 18 84 65 64 111 44 65Z" fill="#f6f2d8" stroke="#a48752" stroke-width="3"/>',
 'realm-dark-array':'<path d="M10 116V38L29 12H99L118 38V116Z" fill="#262f37" stroke="#927854" stroke-width="5"/><path d="M30 100V42L45 28H83L98 42V100Z" fill="#10171e" stroke="#c49660" stroke-width="4"/><path d="M50 93V39M78 93V39M38 63H90" stroke="#9aa9be" stroke-width="4"/><circle cx="64" cy="68" r="11" fill="#bf6c45"/>',
 'realm-astral-beacon':'<path d="M21 118 39 84 40 32 64 6 88 32 89 84 107 118Z" fill="#373d3c" stroke="#bfa16c" stroke-width="4"/><path d="M64 10 85 43 64 74 43 43Z" fill="#e9e3b9" stroke="#ffefb0" stroke-width="4"/><path d="M29 106H99" stroke="#bca46d" stroke-width="4"/>',
 'realm-astral-heart':'<ellipse cx="64" cy="95" rx="57" ry="24" fill="#303a3a" stroke="#bba066" stroke-width="4"/><path d="M64 3 103 53 64 105 25 53Z" fill="#b8bbb1" stroke="#dfc47b" stroke-width="5"/><path d="M64 3 64 105 103 53Z" fill="#555e5d"/><circle cx="64" cy="53" r="18" fill="#fff3c0"/>',
 'realm-ticket':'<path d="M12 34H116V92H12L23 63Z" fill="#d8bd89" stroke="#6f5840" stroke-width="4"/><path d="M29 46H94M29 55H103M29 74H84" stroke="#51432e" stroke-width="3"/><text x="55" y="69" font-size="17" font-family="serif" fill="#5b4734">11:17</text>',
 'realm-dark-ticket':'<rect x="7" y="18" width="114" height="99" rx="3" fill="#514536" stroke="#a68c63" stroke-width="4"/><rect x="19" y="31" width="90" height="48" fill="#181f25" stroke="#a78b57" stroke-width="3"/><rect x="19" y="78" width="90" height="12" fill="#b9a17a"/><path d="M64 31V79" stroke="#8e795a" stroke-width="4"/><rect x="42" y="56" width="22" height="11" fill="#c5af82"/>',
 'realm-departures':'<rect x="7" y="14" width="114" height="94" rx="3" fill="#24282a" stroke="#a3865e" stroke-width="4"/><path d="M15 43H113M15 65H113M15 87H113" stroke="#80765e" stroke-width="2"/><text x="17" y="32" font-family="monospace" font-size="12" fill="#e7cd8b">DEPARTURES</text><text x="18" y="58" font-family="monospace" font-size="12" fill="#c8b38d">3  11:17</text><text x="18" y="79" font-family="monospace" font-size="11" fill="#edb266">BOARDING</text><path d="M33 108V122M96 108V122" stroke="#777a74" stroke-width="5"/>',
 'realm-platform-speaker':'<path d="M59 49H69V123H59Z" fill="#85817a"/><path d="M32 20 93 7 117 47 94 81 32 66Z" fill="#283038" stroke="#a38b66" stroke-width="4"/><ellipse cx="95" cy="43" rx="22" ry="35" fill="#131e26" stroke="#b1a187" stroke-width="4"/><circle cx="95" cy="43" r="10" fill="#795d42"/>',
 'realm-signal':'<rect x="18" y="19" width="92" height="108" rx="4" fill="#353c40" stroke="#aa946b" stroke-width="4"/><rect x="32" y="34" width="64" height="26" fill="#101a22"/><circle cx="48" cy="46" r="7" fill="#a8bf90"/><circle cx="78" cy="46" r="7" fill="#c56d4a"/><path d="M64 104V74" stroke="#bdb7a5" stroke-width="9"/><path d="M64 74 81 64" stroke="#d3ab6c" stroke-width="9"/>'
}
for k,v in shapes.items():
 (OUT/(k+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><defs><radialGradient id="glow"><stop stop-color="#fffff0"/><stop offset="1" stop-color="#888f80"/></radialGradient></defs>'+v+'</svg>')
# Original source inks and concept art are preserved separately; derivatives only here.
origin=ROOT.parent
im=Image.open(origin/'dark-place-original-image.png').convert('RGB');im.thumbnail((1280,720));im.save(ROOT/'assets/cinematic/dark-arrival.webp',quality=90)
im.save(ROOT/'assets/encounter/arenas/battle-dark.webp',quality=87)
j=Image.open(origin/'june-original.png').convert('RGBA');j.thumbnail((640,720));j.save(ROOT/'assets/cinematic/portraits/june.webp',quality=90)
# Draw original readable field poses independent of portrait scale.
for pose in ['idle','talk','step','concern']:
 im=Image.new('RGBA',(64,88));d=ImageDraw.Draw(im)
 shift=2 if pose=='step' else 0
 d.ellipse((12,78,54,86),fill=(0,0,0,75))
 d.polygon([(21,51),(43,51),(48,76),(38,82),(32,67),(25,82),(14,77)],fill='#343d45',outline='#182027')
 d.rounded_rectangle((17,28,47,62),radius=8,fill='#66715c',outline='#283630',width=2)
 d.polygon([(17,35),(8,55),(14,66),(20,55),(23,39)],fill='#56634f',outline='#29352e')
 d.polygon([(46,35),(55,49-shift),(55,58-shift),(45,58),(40,41)],fill='#69765f',outline='#29352e')
 d.rectangle((27,44,39,50),fill='#bba97e');d.line((32,34,32,61),fill='#3a453d',width=2)
 d.ellipse((19,5,45,34),fill='#ab6c4b',outline='#302a28',width=2)
 d.polygon([(18,17),(18,9),(27,3),(39,5),(48,15),(44,25),(40,15),(32,20),(22,15),(22,28),(18,24)],fill='#392e2b')
 d.rectangle((24,21,27,23),fill='#29242a');d.rectangle((36,21,39,23),fill='#29242a')
 if pose=='talk':d.ellipse((29,27,34,30),fill='#54312b')
 else:d.line((29,28,34,28),fill='#54312b',width=1)
 if pose=='concern':d.line((24,18,29,20),fill='#302a28',width=2);d.line((35,20,40,18),fill='#302a28',width=2)
 d.rectangle((48,51-shift,57,55-shift),fill='#d4bd8f',outline='#705e41')
 im.save(ROOT/f'assets/sprites/actors/june-{pose}.png')
 if pose=='idle':im.save(ROOT/'assets/sprites/map-june.png')
files=[OUT/('floor-'+k.replace('_','-')+'.webp') for k in ['expedition','astral_approach','astral_vault','dark_street','dark_station','dark_platform']]+[OUT/(k+'.svg') for k in shapes]+[ROOT/'assets/cinematic/dark-arrival.webp',ROOT/'assets/encounter/arenas/battle-dark.webp',ROOT/'assets/cinematic/portraits/june.webp',ROOT/'assets/sprites/map-june.png']+list((ROOT/'assets/sprites/actors').glob('june-*.png'))
(ROOT/'data/realm-art-manifest.json').write_text(json.dumps({'provenance':'GreenKappa Labs original procedural level plates and props; original AI-assisted cinematic and portrait; source masters preserved separately','sourceMasters':{p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [origin/'dark-place-original-image.png',origin/'june-original.png']},'runtime':{str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files}},indent=2)+'\n')
