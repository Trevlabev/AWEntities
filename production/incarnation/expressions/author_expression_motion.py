"""Animate original expression art, preserve original emotion, transparent alpha, exact rest frame.
Manually reviewed landmarks in canonical 256-space, not inferred from a generic face."""
from pathlib import Path
from PIL import Image, ImageDraw
from scipy.ndimage import map_coordinates
import numpy as np,math,json,hashlib,argparse
p=argparse.ArgumentParser();p.add_argument('--portraits',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
# eye left/right, mouth center, whether existing expression has closed eyes
L={
 'vale':[(128,95),(160,96),(144,128)],
 'inez':[(112,75),(145,68),(138,104)],
 'cal':[(111,73),(145,64),(132,102)],
 'rhea':[(121,80),(151,78),(139,108)],
 'june':[(111,42),(141,37),(127,64)],
 'mara':[(119,64),(155,62),(141,95)],
 'lena':[(109,62),(142,55),(130,88)],
 'occupant':[(117,88),(154,82),(136,116)],
}
# Subtle deviations between reviewed expression artwork; relieved Rhea/Mara are already closed.
offsets={'rhea-relieved':[(1,4),(0,4),(0,1)],'rhea-focused':[(0,6),(0,5),(0,8)],'june-focused':[(0,3),(-2,3),(1,7)],'june-relieved':[(0,3),(0,3),(0,7)],'mara-focused':[(0,3),(0,4),(0,1)],'mara-relieved':[(0,5),(0,3),(0,2)],'occupant-relieved':[(0,2),(0,1),(0,0)]}
S=256;Y,X=np.mgrid[:S,:S].astype(np.float32)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def local(x,y,rx,ry):
 return np.exp(-(((X-x)/rx)**2+((Y-y)/ry)**2)*2.0)
def image_frame(src,landmarks,k,speaking,closed):
 # Exactly no displacement at first/last loop seam.
 t=k/31; env=math.sin(math.pi*t)**2
 # A softly closed eye for just three frames, with rest between.
 blink=max(0,1-abs(k-19)/2.4)**1.6 if not closed else 0.0
 dx=np.zeros_like(X);dy=np.zeros_like(Y)
 for ex,ey in landmarks[:2]:
  w=local(ex,ey,13,7.0)
  dy+=(Y-ey)*w*blink*1.85
  dx+=.28*math.sin(t*math.tau)*w
 mx,my=landmarks[-1]
 # Small alternating articulation, not phoneme-authoritative lip sync.
 speech=env*(.22+.78*(.5+.5*math.sin(k*1.9))**2) if speaking else 0.0
 dy-=(Y-my)*local(mx,my,13,7)*speech*.48
 # Very slight breath/weight shift in the lower body, not whole portrait bob.
 dy+=.85*env*local(132,202,85,50)
 out=np.stack([map_coordinates(src[:,:,i],[Y+dy,X+dx],order=1,mode='nearest') for i in range(4)],axis=-1)
 return Image.fromarray(np.uint8(np.clip(out,0,255)+.5),"RGBA")
rows=[];contact=Image.new('RGB',(768,184*8),'#17242b');d=ImageDraw.Draw(contact)
for f in sorted(a.portraits.glob('*.webp')):
 role=f.stem.rsplit('-',1)[0]
 if role not in L:continue
 base=Image.open(f).convert("RGBA").resize((S,S),Image.Resampling.LANCZOS)
 src=np.array(base,dtype=np.float32)
 lm=[(x+o[0],y+o[1]) for (x,y),o in zip(L[role],offsets.get(f.stem,[(0,0)]*3))]
 closed=f.stem in ('rhea-relieved','mara-relieved')
 atlas=Image.new("RGBA",(2048,2048));frames=[]
 for talking in [False,True]:
  for k in range(32):
   frame=base if k in (0,31) else image_frame(src,lm,k,talking,closed)
   idx=len(frames);frames.append(frame);atlas.paste(frame,(idx%8*256,idx//8*256))
 target=a.out/f'{f.stem}-life.webp';atlas.save(target,lossless=True,method=4,exact=True)
 chk=Image.open(target).convert("RGBA")
 assert np.array_equal(np.array(chk.crop((0,0,S,S))),np.array(base))
 assert np.array_equal(np.array(chk.crop((0,1024,S,1280))),np.array(base))
 rows.append({'name':f.stem,'source_sha256':sha(f),'atlas':target.name,'sha256':sha(target),'size':[2048,2048],'cell':256,'columns':8,'idle_frames':32,'speaking_frames':32,'source_closed_eyes':closed,'landmarks':lm})
 if f.stem.endswith('-concern'):
  row=list(L).index(role)
  for col,k in enumerate([0,19,45]):
   im=frames[k].crop((0,0,256,164));contact.paste(im,(col*256,row*184+20),im);d.text((col*256+4,row*184+3),f'{role} {["rest","blink","articulate"][col]}',fill='white')
(a.out/'manifest.json').write_text(json.dumps(rows,indent=2));contact.save(a.out/'review.jpg',quality=93)
print(len(rows),'animated expression atlases; exact original rest poses, 64 frames per atlas')
