"""New first-party location plates and editable procedural architecture.
Uses studio-owned terrain atlas and manually authored geometry only."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter,ImageFont
import numpy as np,random,json,hashlib,math
from scipy.ndimage import gaussian_filter,distance_transform_edt
R=Path(__file__).resolve().parents[1];A=R/'assets/world/dressing';d=json.loads((R/'data/reference.json').read_text()); atlas=Image.open(R/'assets/terrain_atlas.png').convert('RGB');coords=json.loads((R/'data/tiles.json').read_text());T=48
def field(k,w,h,rr):
 a=np.zeros((h,w,3),np.float32)
 for y in range(h//T):
  for x in range(w//T):
   u,v=coords[f'tile-{k}-{rr.integers(0,4)}'];a[y*T:y*T+T,x*T:x*T+T]=np.asarray(atlas.crop((u*T,v*T,(u+1)*T,(v+1)*T)))
 return a
def cell(q):return (round((q[0]+.5)*48),round((q[1]+.5)*48))
def plate(id,seed):
 m=d['maps'][id];W,H=m['width'],m['height'];w,h=W*T,H*T;rg=np.random.default_rng(seed);rr=random.Random(seed);yy,xx=np.indices((h,w),dtype=np.float32)
 walk=np.repeat(np.repeat(np.array(m['walk']).reshape(H,W).astype(bool),T,0),T,1)
 tile=np.array([a.split('-')[1] for a in m['tiles']]).reshape(H,W)
 water=np.repeat(np.repeat(tile=='water',T,0),T,1)
 if id=='listening_gorge':
  under=field('pine',w,h,rg)*np.array([.64,.86,.94]);open_tex=field('grass',w,h,rg)*np.array([.73,.92,.97])
  weight=gaussian_filter(walk.astype(np.float32),8)*.8;rgb=under*(1-weight[:,:,None])+open_tex*weight[:,:,None]
  stream=field('water',w,h,rg)*np.array([.7,.95,1.32]);rgb[water]=stream[water];edge=(np.exp(-distance_transform_edt(water)/11)*water)[:,:,None];rgb=rgb*(1-edge*.54)+np.array([63,116,127])*edge*.54
  rgb*=.9+.12*np.sin(xx*.007+yy*.004)[:,:,None]
  im=Image.fromarray(np.uint8(np.clip(rgb,0,255))).convert('RGBA')
  over=Image.new('RGBA',im.size);dr=ImageDraw.Draw(over)
  gravel=field('gravel',w,h,rg)*np.array([.83,.91,.93]);gravel_tex=Image.fromarray(np.uint8(np.clip(gravel,0,255))).convert('RGBA')
  # Weathered trails, two approaches on south bank and north access shared by both.
  for seq,width in [([(10,21),(10,19),(8,18),(8,15),(8,12)],65),([(10,19),(15,19),(20,19),(24,19)],62),([(24,19),(23,17),(21,15),(21,12)],65),([(8,8),(8,6),(9,4),(14,5),(14,4)],54),([(21,8),(21,7),(20,4),(15,3),(14,2)],61)]:
   pts=list(map(cell,seq));mask=Image.new('L',im.size);md=ImageDraw.Draw(mask);md.line(pts,fill=175,width=width,joint='curve')
   for x,y in pts:md.ellipse((x-width//2,y-width//2,x+width//2,y+width//2),fill=175)
   alpha=np.asarray(mask.filter(ImageFilter.GaussianBlur(3.5)),np.float32)*walk
   alpha*=.84+.16*rg.random(alpha.shape)
   layer=gravel_tex.copy();layer.putalpha(Image.fromarray(np.uint8(alpha)));over.alpha_composite(layer)
  for _ in range(650):
   x=rr.randint(0,w-7);y=rr.randint(0,h-4)
   if water[y,x]:dr.line((x,y,x+rr.randrange(3,22),y),fill=(111,181,189,rr.randrange(18,65)),width=1)
   elif not walk[y,x]:dr.ellipse((x,y,x+rr.randrange(2,6),y+2),fill=(156,121,78,rr.randrange(20,90)))
  # Broken shale ledges, river foam, and cold rock framing. These lie on
  # already blocked banks/water, with both real crossing sockets unobstructed.
  base=Image.open(A/'forest-basalt-outcrop.png').convert('RGBA')
  for y0 in (9*48,12*48):
   for x in range(6,w-30,48):
    if any(abs(x-(q+.5)*48)<52 for q in (8,21)):continue
    rock=base.copy();rock.thumbnail((rr.randrange(48,81),rr.randrange(22,41)),Image.Resampling.LANCZOS)
    if rr.random()<.5:rock=rock.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    over.alpha_composite(rock,(x,min(h-rock.height,y0-rock.height//2)))
  # Dark rock walls occupy boundary cells, never a walkable route.
  for x in (0,w-46):
   for y in range(5,h-26,57):
    if 9*48-40<y<12*48+15:continue
    rock=base.copy();rock.thumbnail((45,64),Image.Resampling.LANCZOS);over.alpha_composite(rock,(x,y))
  for x in range(0,w,3):
   if any(abs(x-(q+.5)*48)<45 for q in (8,21)):continue
   for y0 in (9*48+3,12*48-4):
    y=y0+int(5*math.sin(x*.046)+3*math.sin(x*.11))
    dr.line((x,y,x+6,y+1),fill=(101,165,172,rr.randrange(30,115)),width=2)
  # Cables and numbered signal posts mark the route by real objects, not arrows.
  for x,y in [(4,18),(7,12),(20,12),(24,19)]:
   xx0,yy0=cell((x,y));dr.ellipse((xx0-32,yy0-16,xx0+32,yy0+16),fill=(25,36,37,75))
  for x in [8,21]:
   cx,cy=cell((x,12));dr.line((cx-19,cy-23,cx+19,cy-23),fill='#a1a397',width=4)
   dr.rectangle((cx-22,cy-22,cx-16,cy-6),fill='#8d7356');dr.rectangle((cx+16,cy-22,cx+22,cy-6),fill='#8d7356')
  im=Image.alpha_composite(im,over);rgb=np.asarray(im.convert('RGB'),dtype=np.float32)
  for x,y,rad,col in [(8,12,110,(32,20,2)),(21,12,105,(7,23,33)),(14,4,125,(33,20,3)),(4,18,45,(17,10,0)),(24,19,50,(18,11,0))]:
   cx,cy=cell((x,y));weight=np.exp(-((xx-cx)**2+(yy-cy)**2)/rad**2);rgb+=weight[:,:,None]*np.array(col)
 else:
  # A designed industrial listening chamber, radial mouth with elevated catwalk.
  steel=field('steel',w,h,rg)*np.array([.64,.78,.91]);rgb=steel
  rgb*=np.clip(.93+.20*np.sin(xx*.015+yy*.007),.68,1.13)[:,:,None]
  im=Image.fromarray(np.uint8(np.clip(rgb,0,255))).convert('RGBA');over=Image.new('RGBA',im.size);dr=ImageDraw.Draw(over)
  cx,cy=cell((13,6))
  dr.rounded_rectangle((1*T,1*T,(W-1)*T,(H-1)*T),radius=20,outline='#9b9680',width=5)
  # Radial conduit paths are environment decoration beneath actual traversable deck.
  for r,c,ww in [(180,(11,28,37,200),23),(151,(83,112,115,165),4),(120,(32,48,57,185),12),(89,(157,119,73,190),4),(62,(15,31,42,210),10)]:
   dr.ellipse((cx-r,cy-r*.68,cx+r,cy+r*.68),outline=c,width=ww)
  for i in range(24):
   a=i*math.tau/24;x=cx+174*math.cos(a);y=cy+118*math.sin(a);dx=math.cos(a)*11;dy=math.sin(a)*8
   dr.line((x,y,x+dx,y+dy),fill=(170,130,72,180),width=3)
  for seq in [[(13,14),(13,9),(13,6)],[(5,4),(7,4),(9,5)],[(21,4),(19,4),(17,5)],[(13,8),(5,11),(5,4)],[(13,8),(21,11),(21,4)]]:
   pts=list(map(cell,seq));dr.line(pts,fill=(12,24,31,170),width=24,joint='curve');dr.line(pts,fill=(118,117,94,155),width=3,joint='curve')
  for y in [2,12]:
   for x in range(2,W-2,2):
    xx0=x*T;yy0=y*T;dr.line((xx0,yy0,xx0+16,yy0+16),fill=(176,124,70,95),width=3)
  for x,y in [(5,4),(21,4),(13,5)]:
   a,b=cell((x,y));dr.ellipse((a-38,b-16,a+38,b+16),outline=(128,166,166,130),width=2)
  im=Image.alpha_composite(im,over);rgb=np.asarray(im.convert('RGB'),dtype=np.float32)
  for x,y,rad,col in [(13,5,200,(8,30,43)),(5,4,120,(32,15,3)),(21,4,120,(29,14,2)),(13,13,85,(19,12,4))]:
   a,b=cell((x,y));rgb+=np.exp(-((xx-a)**2+(yy-b)**2)/rad**2)[:,:,None]*np.array(col)
 name='lastcall-gorge.webp' if id=='listening_gorge' else 'floor-listening-vault.webp';out=A/name;Image.fromarray(np.uint8(np.clip(rgb,0,255))).save(out,'WEBP',quality=94,method=6);return out
# Original authored listening house facade: distinct brutalist station on cliff.
im=Image.new('RGBA',(390,260));dr=ImageDraw.Draw(im)
dr.polygon([(17,105),(86,62),(301,62),(370,105),(346,128),(47,128)],fill='#2c373c',outline='#8c9388',width=3)
dr.polygon([(43,115),(347,115),(347,229),(43,229)],fill='#515b60',outline='#182c36',width=3)
for y in range(121,224,19):
 dr.line((44,y,346,y),fill='#303d43',width=2)
 for x in range(44+(y%2)*10,347,41):dr.line((x,y,x,y+17),fill='#39454a',width=1)
dr.rectangle((111,121,279,223),fill='#303f43',outline='#83978e',width=3)
dr.rectangle((163,153,228,231),fill='#141e26',outline='#a49169',width=4)
dr.rectangle((171,160,220,225),fill='#2e3d44',outline='#697a80',width=2)
dr.rectangle((211,190,215,198),fill='#d2ae64')
for x in [50,290]:
 dr.rectangle((x,138,x+49,178),fill='#202c39',outline='#92978a',width=3)
 for k in range(3):dr.rectangle((x+5+k*14,144,x+17+k*14,174),fill=('#ba925e','#677a82','#4e656f')[k])
# antenna dish and cable mast
dr.line((195,65,195,8),fill='#323f48',width=8);dr.line((195,65,195,8),fill='#93a6a1',width=2)
for y in [15,30,42]:dr.line((168,y,220,y+5),fill='#a0a49a',width=3)
dr.arc((77,12,155,78),20,250,fill='#8c9e9b',width=7);dr.line((115,54,104,81),fill='#888c7c',width=5)
dr.rectangle((157,102,235,120),fill='#252f34',outline='#ad9e7c',width=2)
font=ImageFont.truetype(str(R/'assets/ui/fonts/BarlowCondensed-Bold.ttf'),17);dr.text((165,103),'LISTENING 06',font=font,fill='#e3c694')
dr.polygon([(147,229),(245,229),(266,244),(127,244)],fill='#6d6b60',outline='#2f3938')
for y in [234,240]:dr.line((135,y,256,y),fill='#373e3e',width=2)
# faint localized wear shader baked only into nontransparent existing colors
a=np.array(im);rng=np.random.default_rng(3);noise=rng.normal(0,2.5,a.shape[:2]);a[:,:,:3]=np.clip(a[:,:,:3].astype(float)+noise[:,:,None],0,255);out=A/'lastcall-house.png';Image.fromarray(a).save(out)
files=[plate('listening_gorge',409),plate('listening_vault',410),out];(R/'data/lastcall-art.json').write_text(json.dumps([{'asset':str(f.relative_to(R)),'sha256':hashlib.sha256(f.read_bytes()).hexdigest(),'source':'original procedural studio composition; existing first-party textures'} for f in files],indent=2)+'\n')
# A purpose-authored battle stage, not the overhead map repurposed as a background:
# monumental receiver, converging industrial deck, disciplined teal/amber light.
W,H=960,576;rg=np.random.default_rng(43);yy,xx=np.indices((H,W),dtype=np.float32)
wall=np.zeros((H,W,3),np.float32);wall[:]=[19,33,44];wall+=np.exp(-((xx-600)**2+(yy-220)**2)/96000)[:,:,None]*np.array([27,29,30]);wall+=rg.normal(0,2,(H,W))[:,:,None]
arena=Image.fromarray(np.uint8(np.clip(wall,0,255))).convert('RGBA');o=Image.new('RGBA',(W,H));s=ImageDraw.Draw(o)
# Center the huge radio parabola behind the encounter, perspective walls.
s.polygon([(0,0),(310,110),(310,310),(0,435)],fill='#243841');s.polygon([(960,0),(650,110),(650,310),(960,435)],fill='#243841')
s.rectangle((310,98,650,310),fill='#35474b',outline='#7c8982',width=3)
for x in range(340,650,60):s.line((x,106,x,304),fill='#25373c',width=2)
for y in range(120,310,40):s.line((311,y,649,y),fill='#26383e',width=2)
for r,col,ww in [(143,'#1b2932',24),(129,'#60736e',6),(107,'#2b4249',19),(85,'#a38a5e',4),(49,'#182b37',7)]:
 s.ellipse((480-r,184-r,480+r,184+r),outline=col,width=ww)
for i in range(16):
 a=i*math.tau/16;x=480+120*math.cos(a);y=184+120*math.sin(a);s.line((x,y,480+93*math.cos(a),184+93*math.sin(a)),fill='#ae976d',width=3)
s.line((480,37,480,8),fill='#8a9c8e',width=5)
# Floor deck perspective and two subtle staging zones.
s.polygon([(0,346),(310,292),(650,292),(960,346),(960,576),(0,576)],fill='#344348')
for y in [334,368,412,472,542]:s.line((0,y,960,y),fill='#263337',width=3)
for x in range(-380,1450,115):s.line((480+(x-480)*.16,292,x,576),fill='#263337',width=2)
for center,cl in [(224,(104,160,148,105)),(736,(181,143,91,105))]:
 s.ellipse((center-130,310,center+130,360),outline=cl,width=4);s.ellipse((center-95,318,center+95,352),outline=(106,121,111,80),width=2)
arena=Image.alpha_composite(arena,o);r=np.array(arena.convert('RGB'),np.float32)
for x,y,rad,c in [(224,285,135,(4,21,15)),(736,285,135,(22,12,4)),(480,184,150,(8,14,16))]:
 r+=np.exp(-((xx-x)**2+(yy-y)**2)/rad**2)[:,:,None]*np.array(c)
r+=rg.normal(0,1.4,r.shape[:2])[:,:,None];r*=np.clip(1-.16*((xx-480)**2/480**2+(yy-288)**2/288**2),.64,1)[:,:,None]
p=R/'assets/encounter/arenas/battle-lastcall.webp';Image.fromarray(np.uint8(np.clip(r,0,255))).save(p,'WEBP',quality=95,method=6)
manifest=R/'data/lastcall-art.json';a=json.loads(manifest.read_text());a.append({'asset':str(p.relative_to(R)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'first-party authored industrial battle arena'});manifest.write_text(json.dumps(a,indent=2)+'\n')

for name,words in [("route-lastcall-gorge-v2.png",["LISTENING","GORGE"]),("route-lastcall-relay-v2.png",["RELAY 06","RETURN"])]:
 im=Image.new("RGBA",(150,132));draw=ImageDraw.Draw(im)
 for x in (18,126):draw.rectangle((x,30,x+6,127),fill="#777d71",outline="#303e3e")
 for i,word in enumerate(words):
  y=14+i*38;draw.rounded_rectangle((6,y,143,y+34),radius=3,fill="#263e43",outline="#b0a58a",width=2)
  f=ImageFont.truetype(str(R/"assets/ui/fonts/BarlowCondensed-Bold.ttf"),22);box=draw.textbbox((0,0),word,font=f);draw.text(((150-box[2])/2,y+4),word,font=f,fill="#e1d1ac")
 p=A/name;im.save(p)
 manifest=R/"data/lastcall-art.json";m=json.loads(manifest.read_text());m.append({"asset":str(p.relative_to(R)),"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"source":"first-party route signage"});manifest.write_text(json.dumps(m,indent=2)+"\n")
