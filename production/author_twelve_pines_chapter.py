"""Original authored material compositions per guest room.
480x288 logical native pixel grid, exported at exact 2x. No external assets.
Only floor finishes and illumination; no new interactables/collisions."""
from pathlib import Path
import hashlib,json
import numpy as np
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parents[1];out=root/'assets/world/dressing'
W,H=480,288
def tone(c,n):return tuple(max(0,min(255,b+n)) for b in c)
def floor(seed,base,material):
 rng=np.random.default_rng(seed);a=np.tile(np.array(base,dtype=float),(H,W,1))
 if material=='wood':
  for j,y in enumerate(range(0,H,9)):
   x=-((j*51)%136)
   while x<W:
    n=int(rng.integers(74,145));v=int(rng.integers(-8,9))
    a[y:y+9,max(0,x):min(x+n,W)]+=v
    a[min(y+8,H-1),max(0,x):min(x+n,W)]-=19
    if x>=0:a[y:y+8,x]-=15
    x+=n
  a+=np.sin(np.arange(W)[None,:]*.21+np.arange(H)[:,None]*1.7)[:,:,None]*1.2
 elif material=='linoleum':
  for y in range(48,H,16):
   for x in range(0,W,24):
    a[y:y+16,x:x+24]+=rng.integers(-6,7);a[y,x:x+24]-=14;a[y:y+16,x]-=8
 else:
  a+=((np.indices((H,W)).sum(axis=0)%2)*1.9)[:,:,None]
 a+=rng.normal(0,.7,(H,W,1))
 return Image.fromarray(np.clip(a,0,255).astype('uint8'),'RGB')
def rug(draw,box,palette,pattern):
 x,y,x2,y2=box;c,edge,ink=palette
 draw.rounded_rectangle((x-2,y-2,x2+3,y2+3),radius=3,fill=tone(c,-28))
 draw.rectangle(box,fill=c)
 for i,v in [(2,edge),(5,tone(ink,-8)),(8,ink)]:draw.rectangle((x+i,y+i,x2-i,y2-i),outline=v)
 if pattern=='floral':
  for xx in range(x+14,x2-10,16):
   for yy in range(y+14,y2-9,15):
    draw.line((xx,yy-5,xx,yy+5),fill=tone(ink,-12))
    draw.polygon([(xx,yy-3),(xx+3,yy),(xx,yy+3),(xx-3,yy)],fill=edge)
  # fine corner motifs
  for cx,cy,dx,dy in [(x+10,y+10,1,1),(x2-10,y+10,-1,1),(x+10,y2-10,1,-1),(x2-10,y2-10,-1,-1)]:
   for j in range(3):draw.line((cx,cy+dy*j*3,cx+dx*(10-j*2),cy+dy*j*3),fill=edge)
 elif pattern=='industrial':
  for xx in range(x+11,x2-10,13):draw.line((xx,y+11,xx,y2-11),fill=tone(c,6))
 else:
  for yy in range(y+12,y2-10,9):draw.line((x+11,yy,x2-11,yy),fill=tone(c,5))
  for xx in range(x+18,x2-12,24):
   for yy in range(y+18,y2-12,24):draw.polygon([(xx-3,yy),(xx,yy-3),(xx+3,yy),(xx,yy+3)],outline=edge)
def finish(name,seed,base,material,areas,lights,wall):
 im=floor(seed,base,material);d=ImageDraw.Draw(im)
 for box,pal,pat in areas:rug(d,box,pal,pat)
 # house finishes: tailored wainscot, inset frames and threshold border
 d.rectangle((0,0,W-1,48),fill=wall)
 for x in range(3,W-5,28):d.rectangle((x,4,min(x+22,W-2),31),outline=tone(wall,-9));d.line((x+2,6,min(x+20,W-2),6),fill=tone(wall,9))
 d.rectangle((0,35,W-1,39),fill=tone(wall,14));d.rectangle((0,45,W-1,49),fill=tone(wall,-27))
 d.line((24,51,24,263,456,263,456,51),fill=tone(base,-26),width=3)
 a=np.array(im,dtype=float);Y,X=np.mgrid[:H,:W]
 # Strong authored areas of light, smoothly quantized to the pixel scale.
 dark=np.clip((np.abs(X-240)/240)**1.7*.16+(np.abs(Y-153)/155)**1.7*.14,0,.28)
 a*=1-dark[:,:,None]
 for x,y,rx,ry,c,strength in lights:
  fall=np.exp(-(((X-x)/rx)**2+((Y-y)/ry)**2)*1.6);fall=np.floor(fall*18)/18
  a+=fall[:,:,None]*np.array(c)*strength
 im=Image.fromarray(np.clip(a,0,255).astype('uint8')).resize((960,576),Image.Resampling.NEAREST)
 p=out/f'chapter-{name}.webp';im.save(p,'WEBP',lossless=True,quality=100,method=6)
 return {'asset':str(p.relative_to(root)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'original':'production/author_twelve_pines_chapter.py','room':name,'rights':'first-party original deterministic material; existing furniture and collision unchanged'}
m=[]
# Inez: a warm, lived-in writing nook; a subdued travel rug and gold lamp pool.
m.append(finish('guest04',4404,(103,67,44),'wood',[
 ((38,70,133,139),((86,42,43),(149,90,67),(124,70,56)),'floral'),
 ((257,85,432,166),((72,48,56),(151,102,73),(106,65,67)),'floral'),
 ((140,177,331,232),((89,47,46),(166,110,75),(130,75,57)),'floral')
],[(310,118,97,61,(39,26,9),.8),(130,183,50,43,(37,18,8),.38),(80,67,72,50,(10,22,34),.45)],(71,43,48)))
# Cal: utilitarian service room, cool blue/green linoleum with mat around workbench.
m.append(finish('guest08',8808,(78,88,85),'linoleum',[
 ((34,67,223,132),((39,58,63),(96,119,112),(65,84,83)),'industrial'),
 ((259,120,426,219),((57,63,70),(110,118,111),(77,88,92)),'industrial')
],[(100,91,91,56,(13,34,35),.85),(340,197,80,58,(8,22,40),.65),(340,79,72,47,(33,19,8),.35)],(39,66,65)))
# Noor: a quiet shared breakfast nook, intentionally softer woven green and amber.
m.append(finish('guest12',1212,(96,86,66),'carpet',[
 ((40,68,134,136),((72,78,52),(151,131,76),(104,106,66)),'woven'),
 ((50,141,193,229),((57,78,65),(153,139,82),(91,106,74)),'floral'),
 ((256,75,431,161),((72,79,63),(140,133,88),(99,104,74)),'woven')
],[(144,185,70,62,(41,28,8),.75),(320,90,80,46,(28,30,14),.72),(382,197,61,53,(10,17,22),.36)],(65,70,50)))
(root/'data/chapter-materials-manifest.json').write_text(json.dumps(m,indent=2)+'\n')
