"""Original stage composition: one shelter, one invading signal. Art only;
all thresholds, authored locations and collision remain in reference.json."""
from pathlib import Path
import hashlib,json,math
import numpy as np
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parents[1];out=root/'assets/world/dressing'
W,H=480,288
def clamp(c):return tuple(int(max(0,min(255,v))) for v in c)
def tone(c,a):return clamp([x+a for x in c])
def room(resolved):
 rng=np.random.default_rng(1313)
 a=np.zeros((H,W,3),np.float32);Y,X=np.mgrid[:H,:W]
 col1=np.array([90,65,47.]);col2=np.array([46,43,48.]) if not resolved else np.array([75,66,49.])
 edge=np.clip((X-275)/125,0,1)
 a[:]=col1*(1-edge[:,:,None])+col2*edge[:,:,None]
 for y in range(46,288,12):
  xpos=-((y*7)%101)
  while xpos<480:
   k=int(rng.integers(70,115));v=int(rng.integers(-9,9))
   a[y:y+12,max(0,xpos):min(xpos+k,W)]+=v
   a[min(y+11,H-1),max(0,xpos):min(xpos+k,W)]-=18
   if xpos>=0:a[y:y+11,xpos]-=12
   xpos+=k
 a+=rng.normal(0,.85,(H,W,1))
 im=Image.fromarray(np.clip(a,0,255).astype('uint8'));d=ImageDraw.Draw(im)
 # Central runner connects guest living area to the actual threshold. No false door.
 d.rectangle((31,133,310,173),fill=(38,30,30));d.rectangle((35,136,308,169),fill=(103,52,49))
 for y in [139,143,163,166]:d.line((36,y,305,y),fill=(144,96,66),width=1)
 for x in range(45,300,14):
  d.polygon([(x,147),(x+5,153),(x,159),(x-5,153)],outline=(169,111,69));d.point((x,153),fill=(213,157,104))
 # Guest bed alcove and gathering area; carpet weave and intentional negative space.
 for box,palette in [((44,55,184,127),((55,65,52),(152,124,79),(87,96,68))),((49,184,188,250),((77,45,45),(165,115,77),(111,65,53))),((214,113,315,196),((60,68,53),(145,128,79),(86,99,70)))]:
  x,y,x2,y2=box;c,b,e=palette;d.rectangle((x-2,y-2,x2+2,y2+2),fill=tone(c,-24));d.rectangle(box,fill=c)
  for j in [2,5,8]:d.rectangle((x+j,y+j,x2-j,y2-j),outline=b if j==5 else e)
  for yy in range(y+11,y2-9,7):
   for xx in range(x+12+(yy%2)*4,x2-11,11):d.line((xx,yy,xx+3,yy+3),fill=e)
 # Right field is deliberately an uninhabitable, buckled projection of the same motel.
 # All marks are floor staining and folded light, not new gameplay terrain.
 if not resolved:
  for x in range(312,463,19):
   for y in range(53,255,21):
    dx=int(4*math.sin((y+x)*.17));dy=int(4*math.cos(x*.19-y*.13))
    sh=(int(41+(x%7)*2),int(43+(y%5)*2),int(53+(x%5)*3))
    d.polygon([(x,y),(x+14,y+dy),(x+16+dx,y+16),(x-2,y+16-dy)],fill=sh)
  for i in range(4):
   for y in range(65,248,13):
    x=328+i*32+int(7*math.sin(y*.12+i*2))
    d.line((x,y,x+12,y-3),fill=(69,69,83),width=1)
 else:
  d.rectangle((329,126,447,233),fill=(58,64,48));d.rectangle((332,129,444,230),outline=(152,132,79),width=2)
 # Inset carrier field: contained in existing space, with old wire routes on floor.
 cx,cy=372,119
 for r in (28,35,43):
  d.ellipse((cx-r,cy-int(r*.50),cx+r,cy+int(r*.50)),outline=(102,88,90) if not resolved else (128,110,76),width=1)
 for x in (328,344,400,416):
  d.line((x,105,x,151,x+int((372-x)*.45),161,x+int((372-x)*.45),210),fill=(83,66,61) if not resolved else (94,80,53),width=2)
 # Upper wall foundation, side skirting and floor register. Physical wall sprites remain.
 d.rectangle((0,0,W-1,46),fill=(57,42,37));d.rectangle((0,41,W-1,48),fill=(104,78,51))
 d.line((24,49,24,130),fill=(29,26,26),width=3);d.line((24,174,24,263,455,263,455,49),fill=(30,26,26),width=3)
 # Light originates from the three guests' lamp and the transmitter. Once separated,
 # warmth returns; the two material zones read as one place.
 a=np.asarray(im).astype(float)
 v=np.clip(.10+.20*(abs(X-240)/240)**1.5+.17*(abs(Y-145)/150)**1.7,0,.38)
 a*=1-v[:,:,None]
 for x,y,rx,ry,col,amp in [(131,104,112,70,(52,27,7),.74),(269,154,78,62,(45,24,7),.72),(113,213,75,51,(31,20,7),.5),(375,112,100,88,(36,9,25) if not resolved else (43,28,7),.82),(349,229,62,33,(14,23,17) if not resolved else (29,19,6),.6)]:
  fall=np.exp(-(((X-x)/rx)**2+((Y-y)/ry)**2)*1.7);fall=np.floor(fall*32)/32
  a+=fall[:,:,None]*np.array(col)*amp
 im=Image.fromarray(np.clip(a,0,255).astype('uint8')).resize((960,576),Image.Resampling.NEAREST)
 name='chapter-thirteen-'+('settled' if resolved else 'tension')+'.webp';p=out/name;im.save(p,'WEBP',lossless=True,quality=100,method=6)
 return {'asset':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'source':'production/author_thirteen.py','state':'settled' if resolved else 'tension','rights':'first-party original composition'}
(root/'data/thirteen-art-manifest.json').write_text(json.dumps([room(False),room(True)],indent=2)+'\n')
