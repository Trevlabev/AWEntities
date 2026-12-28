"""Original portrait-atlas derivatives and hand-authored pixel head families.
Run: python production/recruit/author_recruit.py /path/to/atlas.png
Portrait region masks are restricted to independently drawn anatomical areas.
"""
import sys,json,hashlib,colorsys
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
src=Path(sys.argv[1]);base=Path('assets/recruit')
P=base/'portraits';S=base/'sprites';P.mkdir(parents=True,exist_ok=True);S.mkdir(parents=True,exist_ok=True)
im=Image.open(src).convert('RGB');w,h=im.size
names=['Tousled','Auburn bob','Asymmetric','Close curls','Long waves','Undercut','Tied back','High puff']
# Coordinates at common 400px portrait scale. Polygons deliberately overlap
# hair only where the warm-skin discriminator rejects non-skin highlights.
faces=[
[(130,142),(145,103),(189,67),(225,84),(249,123),(273,124),(295,148),(281,186),(267,191),(281,318),(248,340),(181,334),(180,247),(137,218)],
[(131,147),(145,111),(177,66),(222,84),(253,126),(276,129),(298,156),(281,191),(263,193),(263,321),(255,347),(211,349),(179,264),(134,221)],
[(132,145),(157,95),(180,69),(224,81),(254,119),(274,125),(292,156),(273,192),(264,187),(268,323),(251,343),(211,345),(181,246),(143,226)],
[(126,111),(145,63),(192,50),(229,71),(252,115),(270,115),(289,141),(275,181),(263,175),(280,310),(250,345),(172,347),(156,265),(132,222)],
[(132,141),(149,95),(171,72),(212,78),(251,111),(273,130),(289,155),(275,190),(257,187),(267,331),(248,350),(207,347),(183,263),(137,220)],
[(131,143),(152,93),(185,71),(232,84),(256,127),(277,132),(297,161),(279,190),(259,181),(265,321),(244,348),(207,346),(179,252),(135,223)],
[(121,119),(140,76),(181,65),(221,78),(248,116),(273,125),(288,155),(272,185),(263,184),(267,332),(246,345),(204,345),(166,255),(122,216)],
[(120,142),(128,104),(160,72),(200,70),(232,94),(254,124),(271,131),(288,151),(271,186),(258,184),(271,330),(249,351),(209,341),(180,260),(133,220)]
]
# Hair bounds follow outer silhouettes; skin/background pixel masks remove internal face.
hairs=[
[(58,0),(312,0),(338,124),(318,210),(275,240),(142,245),(65,196),(54,94)],
[(39,7),(318,2),(351,120),(339,227),(271,278),(112,272),(47,228)],
[(41,0),(324,3),(359,134),(312,242),(269,263),(118,267),(38,208)],
[(103,0),(302,0),(321,106),(292,171),(258,181),(116,164),(100,107)],
[(24,3),(330,2),(379,155),(379,280),(340,319),(276,320),(253,240),(132,242),(129,320),(38,314),(12,267)],
[(37,0),(331,1),(333,111),(297,180),(270,211),(124,218),(43,187)],
[(51,0),(327,2),(362,119),(353,244),(280,297),(251,226),(135,262),(63,219)],
[(55,0),(357,0),(375,130),(338,241),(279,278),(260,215),(126,269),(71,241),(43,109)]
]
eyes=[((153,149),(214,132)),((151,157),(207,140)),((144,152),(208,137)),((139,132),(201,116)),((151,155),(211,131)),((149,142),(209,126)),((142,137),(193,121)),((135,158),(188,135))]
def poly(points,sz=400):
 m=Image.new('L',(sz,sz));ImageDraw.Draw(m).polygon(points,fill=255);return np.asarray(m).astype(float)/255
def smooth(m):return np.asarray(Image.fromarray(np.uint8(np.clip(m,0,1)*255)).filter(ImageFilter.GaussianBlur(.55))).astype(float)/255
def ref(a,m,default):
 pixels=a[m>.55]
 if len(pixels)<3:return default
 return '#'+''.join(f'{int(x):02x}' for x in np.median(pixels,axis=0))
def rgbhex(s):return tuple(int(s[i:i+2],16) for i in (1,3,5))
def shade(c,f):return tuple(max(0,min(255,round(a*f))) for a in c)
def tint(px,source,target):return tuple(max(0,min(255,int(v+t-s))) for v,s,t in zip(px,source,target))
def save_masks(path,arrays):
 Image.fromarray(np.dstack([np.uint8(np.clip(a,0,1)*255) for a in arrays]),'RGB').save(path)
refs=[]
for i in range(8):
 a=im.crop((round((i%4)*w/4),round((i//4)*h/2),round((i%4+1)*w/4),round((i//4+1)*h/2))).resize((400,400),Image.Resampling.LANCZOS)
 a.save(P/f'{i}.webp',format='WEBP',quality=94)
 ar=np.asarray(a).astype(float);r,g,b=ar.transpose(2,0,1)
 # Relative hue and anatomy reject teal backdrop, neutral hair, whites and
 # dark inks while preserving natural warm shadows on skin.
 bg=(b>r+5)&(g>r+3)
 warm=np.clip((r-g-3)/15,0,1)*np.clip((g-b+2)/12,0,1)
 face_region=poly(faces[i])
 skin=smooth(face_region*warm*np.clip((r-32)/42,0,1))
 hair_region=poly(hairs[i])
 Y,X=np.indices((400,400))
 # Anatomical feature exclusion prevents light hair palettes from bleaching
 # eyebrows, irises, lips, facial outline, or shadow beneath the chin.
 feature=np.zeros((400,400),float)
 for ex,ey in eyes[i]:
  feature=np.maximum(feature,((abs(X-ex)<25)&(Y>ey-26)&(Y<ey+15)).astype(float))
 ex=(eyes[i][0][0]+eyes[i][1][0])/2;ey=(eyes[i][0][1]+eyes[i][1][1])/2
 feature=np.maximum(feature,((abs(X-(ex+5))<31)&(Y>ey+24)&(Y<ey+68)).astype(float))
 warm_face=face_region*np.clip((r-g-2)/6,0,1)*np.clip((g-b+2)/5,0,1)
 face_block=np.maximum(feature*face_region,warm_face)
 # The neck and jaw cannot be hair even when rendered as dark shadow.
 face_block=np.maximum(face_block,face_region*(Y>ey+60))
 # Hand-authored exclusion of the collar in the short/bob and long-wave bases.
 # The outer shoulder strands may still be tinted; jacket lapels cannot.
 if i in (1,2,6,7):hair_region*=~((Y>244)&(X>137)&(X<302))
 if i==4:hair_region*=~((Y>250)&(X>140)&(X<271))
 hair=smooth(hair_region*(~bg)*(1-face_block)*(1-skin)*np.clip((r+g+b-33)/95,0,1))
 # Blonde and dark hair still retain their rendered highlights and linework.
 shirt_poly=poly([(165,320),(230,332),(285,330),(291,400),(163,400)])
 shirt=smooth(shirt_poly*(Y>310)*(~bg)*np.clip((g-b+3)/22,0,1)*np.clip((g-r+19)/23,0,1)*(1-skin))
 cloth_region=np.clip((Y-225)/42,0,1)
 jacket=smooth(cloth_region*(~bg)*(1-skin)*(1-hair)*(1-shirt)*np.clip((r+g+b-20)/120,0,1)*(1-np.clip((r-b-50)/50,0,1)))
 eye=np.zeros((400,400),float)
 for x,y in eyes[i]:
  eye=np.maximum(eye,np.clip(1-(((X-x)/4.7)**2+((Y-y)/3.8)**2),0,1))
 # Eyes: limit to actual pigment, not eyelid/white.
 eye=smooth(eye*(1-np.clip((r+g+b-300)/150,0,1))*(1-hair))
 save_masks(P/f'{i}-mask.png',[skin,hair,jacket]);save_masks(P/f'{i}-details.png',[eye,shirt,np.zeros_like(eye)])
 natural={'skin':ref(ar,skin,'#ba805d'),'hair':ref(ar,hair,'#51403f'),'jacket':ref(ar,jacket,'#40393b'),'shirt':ref(ar,shirt,'#55574a'),'eyes':ref(ar,eye,'#4c342b')}
 refs.append({'name':names[i],'portrait':natural})
 # Accessory layers with lightweight ink shapes. Hair can obscure lenses.
 for style in range(1,5):
  o=Image.new('RGBA',(400,400));d=ImageDraw.Draw(o)
  e0,e1=eyes[i]
  if style in (1,2):
   dx=e1[0]-e0[0];dy=e1[1]-e0[1];theta=np.arctan2(dy,dx)
   def transform(cx,cy,x,y):return (int(cx+x*np.cos(theta)-y*np.sin(theta)),int(cy+x*np.sin(theta)+y*np.cos(theta)))
   for cx,cy in [e0,e1]:
    if style==1:pts=[(-22,-12),(21,-12),(25,-8),(22,12),(-20,13),(-24,7),(-22,-12)]
    else:pts=[(22*np.cos(t),14*np.sin(t)) for t in np.linspace(0,2*np.pi,30)]
    pts=[transform(cx,cy,x,y) for x,y in pts]
    d.line(pts+[pts[0]],fill=(16,19,23,212),width=3,joint='curve')
    d.line([transform(cx,cy,-18,-10),transform(cx,cy,4,-10)],fill=(157,173,169,145),width=1)
   d.line([transform(*e0,21,-1),transform(*e1,-21,-1)],fill=(17,19,22,230),width=3)
  elif style==3:
   ear=faces[i][6];cx,cy=ear[0]-12,ear[1]+4
   d.ellipse((cx-5,cy-5,cx+6,cy+6),fill=(30,31,33,225),outline=(177,155,96,230),width=2)
   d.line([(cx+2,cy+5),(cx-1,cy+15),(cx-8,cy+25)],fill=(20,22,25,220),width=2)
  else:
   x,y=e1;d.line([(x+12,y+20),(x+17,y+29),(x+22,y+33)],fill=(72,35,38,160),width=2)
  # Hair occludes the accessory, particularly on asymmetric bases.
  oa=np.asarray(o).copy();oa[:,:,3]=(oa[:,:,3]*(1-hair*.94)).astype('uint8')
  Image.fromarray(oa,'RGBA').save(P/f'{i}-accessory-{style}.png')

# Native pixel art head silhouettes, each authored in a 32x48 grid.
# body and animation retain the original 16 frames; only head/cosmetics change.
FRONT_HAIR=[
[(6,11),(9,7),(11,7),(11,5),(16,3),(17,5),(21,4),(22,6),(25,7),(26,11),(24,13),(25,15),(22,16),(22,12),(20,10),(15,13),(13,11),(10,15),(8,15),(8,12)],
[(8,8),(11,5),(20,4),(25,9),(26,15),(25,21),(21,23),(21,17),(23,12),(17,9),(12,11),(10,16),(11,22),(7,20),(6,14)],
[(6,9),(10,5),(17,3),(22,5),(26,8),(27,14),(24,17),(22,15),(23,10),(18,8),(17,15),(12,20),(8,19),(9,14),(6,13)],
[(8,8),(9,6),(11,6),(12,4),(16,4),(17,3),(19,5),(23,5),(24,7),(25,10),(23,13),(21,11),(11,11),(9,13),(7,11)],
[(8,6),(12,4),(19,4),(25,8),(26,14),(28,19),(26,22),(29,26),(25,29),(21,26),(22,16),(23,11),(17,9),(12,11),(10,16),(12,23),(10,28),(6,29),(4,25),(6,21),(4,16),(7,10)],
[(7,10),(7,7),(10,8),(11,5),(15,3),(17,5),(21,4),(25,7),(25,12),(23,13),(21,9),(17,10),(15,15),(12,16),(9,17)],
[(8,8),(11,4),(18,4),(24,7),(26,13),(28,16),(28,20),(25,21),(23,18),(22,11),(16,8),(13,10),(12,18),(10,21),(8,19),(7,14)],
[(9,10),(7,7),(9,5),(12,5),(12,2),(15,1),(18,2),(21,1),(24,4),(26,6),(26,10),(23,13),(24,16),(22,17),(22,11),(19,9),(13,10),(11,13),(9,16),(7,15)]
]
def generate_head(i,dir,skin,hair):
 im=Image.new('RGBA',(32,48));d=ImageDraw.Draw(im);ink=(20,19,25,255)
 skin0=skin;sk1=shade(skin,.78);sk2=shade(skin,1.10);h0=hair;h1=shade(hair,.69);h2=shade(hair,1.25)
 def shape(pts,fill,outline=None):d.polygon(pts,fill=fill,outline=outline)
 if dir=='down':
  face=[(10,10),(22,10),(24,14),(23,18),(20,20),(17,21),(13,20),(10,17),(9,14)]
  if i in (1,2,4,5,7):face=[(11,10),(21,10),(23,14),(22,18),(19,20),(16,21),(12,19),(10,15)]
  if i==3:face=[(9,10),(23,10),(24,14),(23,19),(20,21),(12,21),(9,18)]
  d.rectangle((15,19,19,22),fill=sk1);shape(face,skin0,ink)
  d.line([(12,18),(14,19),(19,19),(21,17)],fill=sk1,width=1)
  d.line([(13,15),(13,17),(15,17)],fill=sk2,width=1)
  shape(FRONT_HAIR[i],h0,ink);d.line([(11,8),(15,6),(19,6),(23,9)],fill=h2,width=1);d.line([(8,12),(10,9)],fill=h1,width=1)
  # Preserve expressive visible eye pixels without drawing through fringe.
  for ex,ey in [(13,15),(20,14)]:
   px=im.getpixel((ex,ey))
   if px[:3] in (skin0,sk1,sk2):
    d.line([(ex-1,ey),(ex,ey)],fill=(34,29,32),width=1)
    d.point((ex,ey+1),fill=(35,31,32))
    d.point((ex+1,ey+1),fill=(232,212,185))
  if im.getpixel((17,18))[:3] in (skin0,sk1,sk2):d.line([(16,18),(18,18)],fill=sk1,width=1)
 elif dir=='up':
  # back silhouette retains each distinct hairstyle, no invented eyes.
  shape([(10,11),(22,11),(23,17),(21,20),(11,20),(9,17)],skin0,ink)
  pts=FRONT_HAIR[i];shape(pts,h0,ink);shape([(9,9),(23,8),(24,15),(22,18),(19,20),(13,20),(9,17)],h0,ink);d.line([(12,9),(15,7),(19,9),(20,15)],fill=h2,width=1)
  if i==6:d.ellipse((21,15,28,23),fill=h0,outline=ink)
  if i==7:d.ellipse((9,2,24,12),fill=h0,outline=ink);d.line([(12,5),(16,3),(20,5)],fill=h2,width=1)
 else:
  # profile viewed left; mirror for right.
  shape([(11,10),(23,10),(24,15),(22,19),(17,21),(12,20),(10,17),(8,16),(10,14)],skin0,ink);d.rectangle((17,20,20,22),fill=sk1);d.point((11,14),fill=(26,23,25));d.point((12,15),fill=sk2)
  pts=FRONT_HAIR[i];shape(pts,h0,ink);shape([(19,10),(25,11),(24,17),(21,20),(19,17)],h0,ink);d.line([(12,7),(16,6),(21,9),(23,13)],fill=h2,width=1)
  if i==6:d.ellipse((24,14,30,20),fill=h0,outline=ink)
  if i==7:d.ellipse((10,2,23,12),fill=h0,outline=ink)
  if dir=='right':im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
 # Add deliberate angular hair highlights and shadows to the solid pixel
 # silhouettes. Keep outline and eyes intact; no noisy random pixels.
 px=im.load()
 for y in range(3,30):
  for x in range(4,29):
   c=px[x,y]
   if c[:3]==h0 and c[3]:
    phase=(x+y*2+i*2)%9
    if phase in (1,2) and y<14:px[x,y]=(*shade(h0,1.28),255)
    elif phase in (6,7) and y>=9:px[x,y]=(*shade(h0,.78),255)
 return im
def masks_for_sprite(im,skin,hair,jacket,shirt):
 a=np.asarray(im).astype(float);r,g,b,alpha=a.transpose(2,0,1);Y,X=np.indices((48,32))
 # exact generated head tones and original warm hands; use known geometry
 # to prevent clothing/skin contamination. Gold badge deliberately excluded.
 warm=(r>g+12)&(g>b+5)
 sk=(warm&(alpha>128)&((Y<23)|((Y>=27)&(Y<=32)))).astype(float)
 hairreg=(Y<=29)&(Y>=0)&(alpha>128)&(np.abs(r-hair[0])+np.abs(g-hair[1])+np.abs(b-hair[2])<max(50,sum(hair)*.38))&(sk==0)
 hairreg&=(Y<21)|((Y<30)&((X<11)|(X>21)))
 cl=(Y>=19)&(Y<35)&(alpha>128)&(sk==0)&(~hairreg)&(np.abs(r-g)<32)&(np.abs(g-b)<35)&(r>25)&(~((r-b)>45))
 sh=cl&(X>=14)&(X<=17)&(Y<=29)&(Y>=23)
 cl=cl&~sh
 eye=np.zeros((48,32),float)
 for x,y in [(12,15),(20,14)]:eye[y,x]=1 if alpha[y,x]>128 else 0
 return [sk,hairreg.astype(float),cl.astype(float)],[eye,sh.astype(float),np.zeros_like(eye)]
for i,item in enumerate(refs):
 art=Image.new('RGBA',(128,192));mask=Image.new('RGB',(128,192));details=Image.new('RGB',(128,192));overlays={j:Image.new('RGBA',(128,192)) for j in range(1,5)}
 natural=item['portrait']
 def lift(c,amount):return tuple(min(255,v+amount) for v in rgbhex(c))
 skin=lift(natural['skin'],15);hair=lift(natural['hair'],17)
 jacket=tuple(max(65,v+17) for v in rgbhex(natural['jacket']));shirt=lift(natural['shirt'],12)
 sprite_natural={**natural,'skin':'#'+''.join(f'{v:02x}' for v in skin),'hair':'#'+''.join(f'{v:02x}' for v in hair),'jacket':'#'+''.join(f'{v:02x}' for v in jacket),'shirt':'#'+''.join(f'{v:02x}' for v in shirt)}
 dirs=['down','left','right','up']
 # Palette-body conversion only within the original walking figure.
 for di,dir in enumerate(dirs):
  head=generate_head(i,dir,skin,hair)
  for frame in range(4):
   b=Image.open(f'assets/sprites/agent-walk-{dir}-{frame}.png').convert('RGBA').resize((32,48),Image.Resampling.NEAREST);pix=b.load()
   for y in range(48):
    for x in range(32):
     r,g,v,a=pix[x,y]
     if y<20:pix[x,y]=(0,0,0,0);continue
     if a<96:continue
     if r>g+17 and g>v+8 and r>100:pix[x,y]=(*tint((r,g,v),(211,157,122),skin),a)
     elif 19<=y<35 and abs(r-g)<24 and abs(g-v)<24 and min(r,g,v)>29:
      if 14<=x<=17 and 23<=y<=29 and dir=='down':pix[x,y]=(*tint((r,g,v),(89,92,86),shirt),a)
      else:pix[x,y]=(*tint((r,g,v),(83,91,89),jacket),a)
   b.alpha_composite(head)
   m,det=masks_for_sprite(b,skin,hair,jacket,shirt)
   # actual natural references match the generated colors, not arbitrary indices.
   for sty,oatlas in overlays.items():
    o=Image.new('RGBA',(32,48));dd=ImageDraw.Draw(o)
    if dir=='down':
     if sty in [1,2]:
      dd.rectangle((10,14,14,16),outline=(21,22,25,255));dd.rectangle((18,13,22,15),outline=(21,22,25,255));dd.line([(14,15),(18,14)],fill=(21,22,25,255))
     elif sty==3:dd.point((23,18),fill=(192,156,85,255));dd.point((23,19),fill=(41,43,44,255))
     else:dd.point((21,17),fill=(112,55,55,240));dd.point((22,18),fill=(112,55,55,240))
    elif dir!='up':
     x=10 if dir=='left' else 21
     if sty in [1,2]:dd.rectangle((x,13,x+3,15),outline=(21,22,25,255))
     elif sty==3:dd.point((20 if dir=='left' else 11,17),fill=(192,156,85,255))
     else:dd.point((x+1,17),fill=(112,55,55,240))
    elif sty==3:dd.point((22,18),fill=(192,156,85,255))
    oatlas.alpha_composite(o,(frame*32,di*48))
   art.alpha_composite(b,(frame*32,di*48));mask.paste(Image.fromarray(np.dstack([np.uint8(x*255) for x in m]),'RGB'),(frame*32,di*48));details.paste(Image.fromarray(np.dstack([np.uint8(x*255) for x in det]),'RGB'),(frame*32,di*48))
 art.save(S/f'{i}.png');mask.save(S/f'{i}-mask.png');details.save(S/f'{i}-details.png')
 for sty,o in overlays.items():o.save(S/f'{i}-accessory-{sty}.png')
 item['sprite']=sprite_natural
# shared regional tint reference and fixed source ID.
manifest={'schema':1,'sourceAtlasSha256':hashlib.sha256(src.read_bytes()).hexdigest(),'portraitSize':400,'spriteFrame':[32,48],'directions':['down','left','right','up'],'bases':refs}
(Path('data/recruit-appearance.json')).write_text(json.dumps(manifest,indent=2)+'\n')
# inspect the authored directional silhouettes together with their actual source portraits.
sheet=Image.new('RGB',(800,560),(17,34,40));d=ImageDraw.Draw(sheet)
for i in range(8):
 x=(i%4)*200;y=(i//4)*280
 p=Image.open(P/f'{i}.webp').resize((160,160));sheet.paste(p,(x+20,y+8))
 a=Image.open(S/f'{i}.png').convert('RGBA')
 for di in range(4):
  fr=a.crop((0,48*di,32,48*(di+1))).resize((40,60),Image.Resampling.NEAREST);sheet.paste(fr,(x+20+di*40,y+174),fr)
 d.text((x+20,y+242),names[i],fill=(235,213,170))
sheet.save(Path('production/recruit/preview-sheet.png'))
