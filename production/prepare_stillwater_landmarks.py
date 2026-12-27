"""Derive transparent, scale-appropriate game sprites from original studio atlas.
Master retains untouched pixels; output names are versioned separately from
procedural fallback and contain real physically grounded site signage.
"""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import json,hashlib
import numpy as np
R=Path(__file__).resolve().parents[1]; master=R/'production/world-masters/stillwater-landmarks-master.png';a=Image.open(master).convert('RGBA');out=R/'assets/world/dressing';font=next((x for x in (R/'assets/ui/fonts').glob('*.ttf') if 'BarlowCondensed' in x.name and ('Medium' in x.name or 'SemiBold' in x.name)),Path('/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf'))
pieces={'landmark-motor-lodge-v2':(7,208,705,572),'landmark-relay-station-v2':(735,74,1255,573),'landmark-bureau-wagon':(35,805,709,1117),'landmark-wayfinding':(741,677,1214,1187)}
records=[]
def make(key,rect):
 im=a.crop(rect); arr=np.array(im);arr[:,:,3][arr[:,:,3]<6]=0;return Image.fromarray(arr)
def write(im,name,extent):
 im.thumbnail(extent,Image.Resampling.LANCZOS);path=out/(name+'.png');im.save(path,optimize=True);records.append({'id':name,'asset':str(path.relative_to(R)),'dimensions':im.size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'source':master.name})
def centered(d,xy,text,size,color):
 f=ImageFont.truetype(str(font),size);b=d.textbbox((0,0),text,font=f);d.text((xy[0]-(b[2]-b[0])/2,xy[1]-(b[3]-b[1])/2-b[1]),text,font=f,fill=color,stroke_width=1,stroke_fill='#302c23')
im=make('motel',pieces['landmark-motor-lodge-v2']);d=ImageDraw.Draw(im);centered(d,(550,47),'TWELVE PINES',26,'#ebcc89');write(im,'landmark-motor-lodge-v2',(350,180))
write(make('relay',pieces['landmark-relay-station-v2']),'landmark-relay-station-v2',(230,220))
write(make('wagon',pieces['landmark-bureau-wagon']),'landmark-bureau-wagon',(180,92))
for k,line1,line2 in [('county-transfer','DIRECTORATE','←  TRANSFER'),('motel-access','TWELVE PINES','MOTOR LODGE  →'),('logging-trail','LOGGING CUT','↑  TRAIL'),('county-return','COUNTY ROAD','↓  RETURN'),('relay-trail','RELAY 06','SERVICE  →')]:
 im=make('sign',pieces['landmark-wayfinding']);d=ImageDraw.Draw(im)
 centered(d,(236,120),line1,42 if len(line1)<12 else 36,'#e9dec1');centered(d,(236,247),line2,39 if len(line2)<15 else 32,'#d8c3a0')
 write(im,'route-'+k+'-v2',(150,164))
(R/'data/stillwater-landmarks-manifest.json').write_text(json.dumps({'sourceSha256':hashlib.sha256(master.read_bytes()).hexdigest(),'provenance':'Original AI-assisted GKL landmark sheet; licensed project assets used only as visual reference; no third-party game assets. Master preserved.', 'assets':records},indent=2)+'\n')
