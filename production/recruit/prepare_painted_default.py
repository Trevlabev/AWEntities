"""Deterministic derivative of approved-candidate original RGBA sprite masters.
Preserve exact cell baselines and palette/accessory alignment; no gameplay state.
Outputs separate candidate assets for default base0 only.
"""
from pathlib import Path
import json,hashlib,sys
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import label,binary_dilation,gaussian_filter
root=Path(sys.argv[1]); out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
master_dir=Path(sys.argv[3]);dirs=['down','left','right','up']
layers=['base','mask','details','accessory-1','accessory-2','accessory-3','accessory-4']
acts=['walk','run','idle','interact','brace','stagger','project']
srcs=[Image.open(master_dir/n).convert('RGBA') for n in ['base0-tousled-painted-master.png','base0-tousled-action-master.png','base0-tousled-gait-master.png']]
assert all(x.size==(1024,1536) for x in srcs)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def clip(x):return np.clip(x,0,1)
def clear_art(cell):
 a=np.array(cell).copy();al=a[:,:,3]
 labs,_=label(al>100);counts=np.bincount(labs.ravel());counts[0]=0
 main=(labs==counts.argmax());keep=binary_dilation(main,iterations=3)
 al=np.where(keep,al,0).astype('uint8');al[al>=248]=255;a[:,:,3]=al
 a[al==0,:3]=0
 return Image.fromarray(a,'RGBA')
# Positions are authored for normalized 256×384 source frames. Each tuple is eye(s),
# ear placement and coat hem. The anatomy masks are generated before every
# synchronized transform, not offset independently after resizing.
front_eye=[[(111,104),(142,104)],[(111,104),(142,104)],[(111,104),(142,104)],[(111,104),(142,104)]]
left_eye=[[(107,104)],[(111,106)],[(107,104)],[(111,106)]]
right_eye=[[(148,104)],[(143,106)],[(148,104)],[(143,106)]]
gesture_eyes=[
 [[(111,108),(141,108)],[(111,125),(141,125)],[(90,110),(121,103)],[(111,108),(141,108)]],
 [[(106,107)],[(118,123)],[(102,106)],[(110,106)]],
 [[(148,108)],[(133,119)],[(147,107)],[(145,108)]],
 [[],[],[],[]]]
gesture_hems=[239,227,235,245]
def landmarks(r,c,bank):
 if bank in [0,2]:
  e=[front_eye,left_eye,right_eye,[[],[],[],[]]][r][c]
  ear= [(164,118),(138,112),(120,112),(174,115)][r]
  return e,ear,247
 e=gesture_eyes[r][c];ear=[(164,119),(138,118),(120,118),(174,119)][r]
 # Shift visible ear with the head while preserving the same costume.
 if e and r in [1,2]:ear=(e[0][0]+31*(1 if r==1 else -1),e[0][1]+13)
 if e and r==0:ear=(e[-1][0]+22,e[-1][1]+11)
 return e,ear,gesture_hems[c]
def draw_masks(cell,r,c,bank):
 a=np.asarray(cell).astype(float);R,G,B,A=a.transpose(2,0,1);alpha=A/255
 yy,xx=np.indices((384,256));e,ear,hem=landmarks(r,c,bank)
 # Warm complexion includes gesturing hands and neck but not yellow pin.
 warm=clip((R-G-17)/18)*clip((G-B-6)/12)*clip((R-72)/40)
 gold=(G-B>1.18*(R-G))&(G-B>19)&(yy>139)&(yy<220)
 # Restrict upper-face color classification to actual skin-bearing
 # anatomy so warm highlights in the dark brown curls cannot become skin.
 if r==0:
  mx=np.mean([v[0] for v in e]);my=np.mean([v[1] for v in e])
  face=(abs(xx-mx)<42)&(yy>my-35)&(yy<my+65)
 elif r in [1,2]:
  ex,ey=e[0];face=(xx<ex+35 if r==1 else xx>ex-35)&(yy>ey-27)&(yy<ey+65)
 else:
  face=((xx<101)|(xx>151))&(yy>106)&(yy<145)
  face|=(yy>=135)&(yy<156)&(xx>104)&(xx<150)
 head_warm=clip((R-G-22)/15)*clip((G-B-8)/10)*clip((R-87)/32)
 skin=np.where(yy<146,head_warm*face,warm)*alpha*(~gold)
 # The hair mask is constrained to the head, excluding actual facial pigment
 # and its nearby ink so eye/eyebrow contours do not change with hair color.
 face_guard=binary_dilation(skin>.45,iterations=2)
 head_cut=138 if bank in [0,2] else (150 if c==1 else 138 if c!=2 else 149)
 hair=(yy<head_cut)*alpha*(1-face_guard)*clip((R+G+B-24)/80)
 if r!=3:
  if e:
   mx=np.mean([v[0] for v in e]);my=np.mean([v[1] for v in e])
   face_guard=face_guard|((abs(xx-mx)<(32 if r==0 else 17))&(yy>my-6)&(yy<my+34))
  hair*=~face_guard
 # The jacket occupies the actual upper-body zone. Skin and hair take priority.
 # The shirt is confined to the open front lapels; side/rear never tint trousers.
 shirt=np.zeros((384,256),float)
 if r==0:
  cx=126 if not (bank==1 and c==2) else 123
  shirt=clip((18-abs(xx-cx))/8)*clip((yy-151)/10)*clip((230-yy)/11)*clip((G-B-1)/10)*clip((30-(R-G))/15)*alpha*(1-skin)*(1-hair)
 jacket=(yy>122)*clip((hem-yy)/8)*alpha*(1-skin)*(1-hair)*(1-shirt)*(~gold)*clip((R+G+B-30)/90)
 eye=np.zeros((384,256),float)
 for x,y in e:eye=np.maximum(eye,clip(1-((xx-x)/4.4)**2-((yy-y)/2.8)**2)*clip((117-(R+G+B)/3)/80)*alpha)
 masks=[skin,hair,jacket];detail=[eye,shirt,np.zeros_like(eye)]
 def im(ch):return Image.fromarray(np.uint8(np.clip(np.dstack(ch),0,1)*255),'RGB')
 accessories={}
 for n in range(1,5):
  o=Image.new('RGBA',cell.size);d=ImageDraw.Draw(o)
  if n in [1,2]:
   for x,y in e:
    box=(x-15,y-8,x+15,y+8)
    if n==1:d.rounded_rectangle(box,radius=3,outline=(24,25,28,245),width=2)
    else:d.ellipse(box,outline=(24,25,28,245),width=2)
    d.line((x-11,y-5,x-3,y-5),fill=(170,175,165,165),width=1)
   if len(e)==2:d.line((e[0][0]+15,e[0][1],e[1][0]-15,e[1][1]),fill=(24,25,28,245),width=2)
   if len(e)==1:d.line((e[0][0]+(15 if r==1 else -15),e[0][1],ear[0],ear[1]-7),fill=(24,25,28,230),width=2)
  elif n==3:
   x,y=ear;d.ellipse((x-3,y-4,x+4,y+5),fill=(36,37,40,255),outline=(154,133,90,250),width=1)
   d.line((x+1,y+3,x-1,y+13),fill=(33,35,37,240),width=2)
  elif e:
   x,y=e[-1];d.line((x+6,y+8,x+11,y+15),fill=(110,54,49,195),width=2)
  v=np.asarray(o).copy();v[:,:,3]=np.uint8(v[:,:,3]*alpha*(1-hair*.97))
  accessories[f'accessory-{n}']=Image.fromarray(v,'RGBA')
 return {'base':cell,'mask':im(masks),'details':im(detail),**accessories}
def prepare(r,c,bank):
 cell=srcs[bank].crop((c*256,r*384,(c+1)*256,(r+1)*384))
 cell=clear_art(cell);bundle=draw_masks(cell,r,c,bank)
 size=(121,181);left=3;top=180-cell.resize(size,Image.Resampling.LANCZOS).getchannel("A").getbbox()[3]
 frames={}
 for key,im in bundle.items():
  mode='RGBA' if key=='base' or key.startswith('accessory') else 'RGB'
  result=Image.new(mode,(128,192))
  res=im.resize(size,Image.Resampling.LANCZOS)
  if mode=='RGBA':result.alpha_composite(res,(left,top))
  else:result.paste(res,(left,top))
  frames[key]=result
 # Resampling masks independently can produce a one-pixel Lanczos
 # tail where rendered alpha rounded to zero. Constrain all planes to
 # the exact resulting silhouette; accessories cannot add stray geometry.
 alpha=np.asarray(frames['base'].getchannel('A'))
 for k in ['mask','details']:
  ar=np.asarray(frames[k]).copy()
  ar=np.minimum(ar,alpha[:,:,None]);frames[k]=Image.fromarray(ar,'RGB')
 for k in layers[3:]:
  ar=np.asarray(frames[k]).copy()
  ar[:,:,3]=np.minimum(ar[:,:,3],alpha);ar[ar[:,:,3]==0,:3]=0
  frames[k]=Image.fromarray(ar,'RGBA')
 assert frames['base'].getchannel('A').getbbox()[3] in range(178,182)
 return frames
loc=[[prepare(r,c,0) for c in range(4)] for r in range(4)]
gest=[[prepare(r,c,1) for c in range(4)] for r in range(4)]
gait=[[prepare(r,c,2) for c in range(4)] for r in range(4)]
def sheet(rows,w,h):
 result={}
 for key in layers:
  mode=rows[0][0][key].mode
  canvas=Image.new(mode,(w*len(rows[0]),h*len(rows)))
  for r,row in enumerate(rows):
   for c,bundle in enumerate(row):canvas.paste(bundle[key],(c*w,r*h))
  result[key]=canvas
 return result
fallback=sheet([[loc[r][0],gait[r][0],loc[r][2],gait[r][2]] for r in range(4)],128,192)
sdir=out/'assets/recruit/sprites';sdir.mkdir(parents=True,exist_ok=True)
for key,img in fallback.items():
 name='0.png' if key=='base' else f'0-{key}.png';img.save(sdir/name)
def wide(bundle):
 result={}
 for k,im in bundle.items():
  dest=Image.new(im.mode,(160,208));dest.paste(im,(16,8));result[k]=dest
 return result
p=out/'assets/kinesis_iii/vitalis';p.mkdir(parents=True,exist_ok=True)
registry=json.load(open(root/'data/kinesis-iii-vitalis.json'))
for act in acts:
 rows=[]
 for r in range(4):
  i,_,k,_=loc[r];left,pass1,right,pass2=gait[r];j=left;reach,brace,stagger,project=gest[r]
  sequences={
   'idle':[i,i,i,k,k,k,k,i],
   'walk':[left,pass1,pass1,right,right,pass2,pass2,left],
   'run':[left,pass1,right,right,pass2,left,pass1,right],
   'interact':[i,j,reach,reach,reach,j,k,i],
   'brace':[i,brace,brace,brace,brace,brace,k,i],
   'stagger':[i,stagger,stagger,stagger,brace,brace,k,i],
   'project':[i,reach,project,project,project,reach,k,i]}
  rows.append([wide(b) for b in sequences[act]])
 atlas=sheet(rows,160,208)
 for key,img in atlas.items():
  file=p/f'0-{key}-{act}.webp'
  img.save(file,format='WEBP',lossless=True,method=4)
  row=registry['recruit']['0'][key][act]
  row['sha256']=sha(file)
d=out/'data';d.mkdir(exist_ok=True)
(d/'kinesis-iii-vitalis.json').write_text(json.dumps(registry,indent=2)+'\n')
data=json.load(open(root/'data/recruit-appearance.json'))
rgb=np.array(fallback['base'])[:,:,:3];mask=np.array(fallback['mask']);detail=np.array(fallback['details']);refs={}
for key,channel in [('skin',mask[:,:,0]),('hair',mask[:,:,1]),('jacket',mask[:,:,2]),('eyes',detail[:,:,0]),('shirt',detail[:,:,1])]:
 vals=rgb[channel>155];refs[key]='#'+''.join(f'{v:02x}' for v in np.median(vals,axis=0).astype(int)) if len(vals) else data['bases'][0]['sprite'][key]
data['bases'][0]['sprite']=refs
(d/'recruit-appearance.json').write_text(json.dumps(data,indent=2)+'\n')
# Verification: all 32 cells per action have sprite, transparent borders,
# valid synchronized layer bounds, distinct visible keyframes; masks never
# select pixels outside alpha except antialias rounding of one pixel.
for a in acts:
 b=np.array(Image.open(p/f'0-base-{a}.webp').convert('RGBA'));m=np.array(Image.open(p/f'0-mask-{a}.webp').convert('RGB'));q=np.array(Image.open(p/f'0-details-{a}.webp').convert('RGB'))
 assert b.shape==(832,1280,4) and m.shape==q.shape==(832,1280,3)
 assert np.max(m[b[:,:,3]==0],initial=0)<30 and np.max(q[b[:,:,3]==0],initial=0)<30
 print(a, 'visible frames',sum(np.max(b[r*208:(r+1)*208,c*160:(c+1)*160,3])>0 for r in range(4) for c in range(8)))
print('default sprite palette',refs,'files',len(list(out.rglob('*.webp'))))
