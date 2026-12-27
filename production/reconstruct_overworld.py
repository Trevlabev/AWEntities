"""Design physical location plates and reusable threshold/landmark masters.
Original geometry + existing studio-owned terrain material. Coordinates are the
canonical 24-unit grid; painting cannot create a new gameplay affordance.
"""
from pathlib import Path
import json,hashlib,math,random
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
import numpy as np
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'assets/world/dressing'; MAPS=json.loads((ROOT/'data/reference.json').read_text())['maps']
S=2
fontpath=ROOT/'assets/ui/fonts/BarlowCondensed-SemiBold.ttf'
if not fontpath.exists(): fontpath=Path('/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf')
def font(size): return ImageFont.truetype(str(fontpath),size)
def inkfill(im,points,base,seed):
    """Real textured paint inside author-defined polygon, with subtle tonal wear."""
    mask=Image.new('L', im.size); ImageDraw.Draw(mask).polygon(points,fill=255)
    w,h=im.size; r=np.random.default_rng(seed); y,x=np.indices((h,w))
    n=r.normal(0,3.2,(h,w))+np.sin(x*.13+y*.092)*2+np.sin(y*.37)*1.4
    color=np.clip(np.array(base)[None,None,:]+n[:,:,None],0,255).astype('uint8'); layer=Image.fromarray(color,'RGB').convert('RGBA')
    im.paste(layer,(0,0),mask)
def outline(d,points,color,width=2):d.line(points+[points[0]],fill=color,width=width,joint='curve')
def building(name,w,h,kind):
    im=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(im); x=12; right=w-12; top=12; eave=int(h*.58); base=h-14
    # Sloped roof in top-down 3/4 perspective; front wall, bevel, fascia.
    inkfill(im,[(x+8,top+9),(right-8,top+9),(right-1,eave),(x+1,eave)],(48,56,51) if kind=='motel' else (45,54,58),332); d=ImageDraw.Draw(im)
    for yy in range(top+16,eave-2,10):
        d.line((x+6,yy,right-5,yy),fill=(31,41,42,155),width=2)
        for xx in range(x+18+(yy//10%2)*9,right-7,20): d.line((xx,yy,xx,yy+8),fill=(72,79,72,150),width=1)
    d.polygon([(x+8,top+9),(right-8,top+9),(right-15,top),(x+15,top)],fill='#68736b');d.line((x+15,top,right-15,top),fill='#9b9b89',width=2)
    inkfill(im,[(x+5,eave),(right-5,eave),(right-5,base),(x+5,base)],(117,101,86) if kind=='motel' else (85,97,99),272)
    d=ImageDraw.Draw(im);d.rectangle((x,eave-4,right,eave+5),fill='#3c4140');d.line((x,eave-5,right,eave-5),fill='#b8a98a',width=2)
    for yy in range(eave+12,base,9):d.line((x+6,yy,right-6,yy),fill=(39,42,40,82),width=1)
    d.rectangle((x+4,base-8,right-4,base),fill='#454745');d.line((x+5,base,right-5,base),fill='#222b2d',width=3)
    # Front bays are architectural context only. One actual scene transfer is represented by painted access route.
    bays=4 if kind=='motel' else 2; bay=(right-x-22)/bays
    for i in range(bays):
        cx=int(x+11+(i+.5)*bay); ww=int(bay*.54); wy=eave+10; wh=max(12,base-wy-12)
        d.rectangle((cx-ww//2-3,wy-3,cx+ww//2+3,wy+wh+3),fill='#a29176' if kind=='motel' else '#87908a')
        d.rectangle((cx-ww//2,wy,cx+ww//2,wy+wh),fill='#242e32')
        if kind=='motel':
            d.rectangle((cx-ww//2+2,wy+2,cx-2,wy+wh-2),fill='#be9256' if i in [0,3] else '#515959');d.rectangle((cx+2,wy+2,cx+ww//2-2,wy+wh-2),fill='#775331' if i in [0,3] else '#384549'); d.line((cx-ww//2+1,wy+wh*.66,cx+ww//2-1,wy+wh*.66),fill='#26292b',width=2)
        else:
            for j in range(wy+4,wy+wh-3,5):d.line((cx-ww//2+3,j,cx+ww//2-3,j),fill='#5b847b',width=1)
    # Landmark typography on a dark fascia; distinct from a generic floating UI label.
    text='TWELVE PINES  •  MOTOR LODGE' if kind=='motel' else 'STILLWATER  /  RELAY 06'
    fs=font(14 if kind=='motel' else 11); box=d.textbbox((0,0),text,font=fs);tw=box[2]-box[0]; yy=int(eave*.57)
    d.rounded_rectangle((w//2-tw//2-9,yy-4,w//2+tw//2+9,yy+19),radius=2,fill='#222e2c',outline='#a28d64',width=1);d.text((w//2-tw//2,yy-1),text,font=fs,fill='#e5d4b1')
    d.line((x+1,base+2,right-1,base+2),fill=(21,26,26,180),width=3)
    im.save(OUT/(name+'.png'))
# Unique architecture replaces existing blocked forest/cabin footprints.
building('landmark-twelve-pines',244,153,'motel');building('landmark-relay-station',150,132,'relay')
def threshold(name,orientation,locked=False,kind='bureau'):
    # The opening itself reads as a real, grounded passage, never as a freestanding portal.
    im=Image.new('RGBA',(96,96));d=ImageDraw.Draw(im)
    metal='#818e86' if kind=='bureau' else '#9f8060'; dark='#263b3b' if kind=='bureau' else '#3b302c'; inset='#111a1d'; floor='#55665c' if kind=='bureau' else '#6b5644'; accent='#c9ad77' if kind=='motel' else '#aab6a3'
    if orientation=='north':
        inkfill(im,[(12,5),(84,5),(84,69),(12,69)],(82,89,84) if kind=='bureau' else (92,72,57),921);d=ImageDraw.Draw(im)
        d.rectangle((21,12,75,73),fill=dark);d.rectangle((29,17,67,76),fill=inset if not locked else metal)
        d.polygon([(29,60),(67,60),(77,81),(19,81)],fill=floor);d.line((19,81,77,81),fill=accent,width=3)
        if locked:
            d.rectangle((31,19,65,69),fill='#5b443d');d.line((48,19,48,69),fill='#1f2322',width=2);d.rectangle((51,44,56,49),fill='#d2a96a')
        d.line((19,12,19,76),fill=metal,width=3);d.line((76,12,76,76),fill=metal,width=3);d.line((15,8,81,8),fill=accent,width=3)
    elif orientation=='south':
        d.polygon([(14,32),(82,32),(77,58),(19,58)],fill=dark);d.polygon([(22,37),(74,37),(68,57),(28,57)],fill=floor if not locked else '#51413c');d.line((15,62,81,62),fill=metal,width=6);d.line((22,31,74,31),fill=accent,width=3); d.line((20,37,15,62),fill=metal,width=3);d.line((76,37,81,62),fill=metal,width=3)
    else:
        # Side-facing doorway rendered as angled wall cutaway, anchored at a threshold tile.
        side=1 if orientation=='east' else -1;cx=48; a=lambda x:cx+x*side
        d.polygon([(a(-19),17),(a(10),7),(a(10),59),(a(-19),78)],fill=dark); d.polygon([(a(-12),26),(a(4),19),(a(4),61),(a(-12),71)],fill=inset if not locked else '#59483d');d.polygon([(a(-12),55),(a(4),49),(a(17),67),(a(-1),79)],fill=floor if not locked else '#57473f');d.line((a(-19),17,a(-19),78),fill=metal,width=4);d.line((a(10),7,a(10),59),fill=metal,width=4);d.line((a(-19),17,a(10),7),fill=accent,width=4);d.line((a(-1),79,a(17),67),fill=accent,width=3)
        if locked:d.line((a(-9),41,a(0),36),fill='#c26753',width=4)
    im.save(OUT/(name+'.png'))
for family in ['bureau','motel']:
    for direction in ['north','south','east','west']:
        for closed in [False,True]:threshold(f'threshold-{family}-{direction}-'+('secured' if closed else 'open'),direction,closed,family)
# Outdoor trail transitions: actual route paint embedded in path. No vertical door or fake sci-fi portal.
for key,label_text,arrow in [('county-transfer','DIRECTORATE','west'),('motel-access','TWELVE PINES','east'),('logging-trail','LOGGING CUT','north'),('county-return','COUNTY ROAD','south'),('relay-trail','RELAY 06','east')]:
    im=Image.new('RGBA',(160,88));d=ImageDraw.Draw(im);d.rounded_rectangle((7,27,153,60),radius=2,fill='#343c38',outline='#b6aa8c',width=2)
    f=font(16);b=d.textbbox((0,0),label_text,font=f);tw=b[2]-b[0];d.text((80-tw/2,34),label_text,font=f,fill='#f1e3c7')
    x,y=80,73;v={'north':(0,-1),'south':(0,1),'east':(1,0),'west':(-1,0)}[arrow];dx,dy=v
    d.polygon([(x+dx*10,y+dy*10),(x-dx*4-dy*6,y-dy*4+dx*6),(x-dx*4+dy*6,y-dy*4-dx*6)],fill='#e2c895');im.save(OUT/(f'route-{key}.png'))
# Draw ground painting with scale-resolved surface marks, weather wear and route hierarchy.
def stroke(d,seq,color,ww):d.line([(int(x*S),int(y*S)) for x,y in seq],fill=color,width=ww*S,joint='curve')
def outdoor(id):
    src=Image.open(OUT/f'outdoor-{id}.webp').convert('RGB'); im=src.convert('RGBA');w,h=im.size
    m=MAPS[id]; over=Image.new('RGBA',im.size); d=ImageDraw.Draw(over); r=random.Random(3201 if id=='road' else 3202)
    def polygon(seq,c):d.polygon([(x*S,y*S) for x,y in seq],fill=c)
    def rect(a,b,c):d.rectangle((a[0]*S,a[1]*S,b[0]*S,b[1]*S),fill=c)
    def organic(points,width,alpha):
        # Variable-width gravel wash: texture survives and the transition dissolves into moss.
        mask=Image.new('L',im.size);md=ImageDraw.Draw(mask);pr=[(int(x*S),int(y*S)) for x,y in points];md.line(pr,fill=alpha,width=int(width*S),joint='curve')
        for x,y in pr:md.ellipse((x-width*S/2,y-width*S/2,x+width*S/2,y+width*S/2),fill=alpha)
        mask=mask.filter(ImageFilter.GaussianBlur(5));ma=np.array(mask,dtype=float);noise=np.random.default_rng(732).uniform(.78,1.05,ma.shape);ma=np.clip(ma*noise,0,255).astype('uint8');rg=Image.new('RGBA',im.size,(157,140,104,0));rg.putalpha(Image.fromarray(ma));over.alpha_composite(rg)
    if id=='road':
        # Darkened paved drive, recognisable road edges and shoulder reflectors.
        polygon([(0,119),(470,119),(511,137),(677,137),(677,190),(470,190),(430,192),(0,192)],(19,30,34,98))
        for y in [129,182]:stroke(d,[(0,y),(432,y),(475,y+(-3 if y>150 else 2))],(180,177,148,155),1)
        for x in range(8,440,58):rect((x,154),(x+31,156),(184,151,88,162))
        # Parking forecourt in actual eastern drive area; paint only, no additional collisions.
        polygon([(447,125),(481,106),(655,113),(687,153),(664,188),(479,190)],(31,37,35,120))
        for x in range(495,655,31):stroke(d,[(x,118),(x+10,143)],(171,164,135,165),1)
        stroke(d,[(480,148),(656,148)],(135,128,107,130),1)
        for x in [473,480,487,494]:rect((x,157),(x+3,178),(196,189,157,150))
        # Unmistakable gravel branch to logging cut and southern span.
        organic([(250,143),(248,130),(246,110),(251,94),(253,76),(251,55),(250,27)],19,68)
        organic([(286,178),(292,197),(289,217),(295,244),(297,276),(299,311)],22,65)
        # Wet blacktop reflectivity and faded tire marks, not a checkerboard.
        for _ in range(130):
            x=r.randrange(12,660);y=r.randrange(130,188); length=r.randrange(3,23)
            d.line((x*S,y*S,(x+length)*S,y*S+r.randrange(-2,3)),fill=(113,139,143,r.randrange(9,40)),width=r.choice([1,1,2]))
        # River bank foam and gravel trail on southern bank; wayfinding along actual passable bridge.
        for y in [13*24+3,16*24-5]:stroke(d,[(0,y),(260,y),(260,y+1)],(108,142,138,105),2);stroke(d,[(338,y),(w/S,y)],(108,142,138,105),2)
        for yy in range(13*24,16*24,5):stroke(d,[(267,yy),(333,yy)],(25,31,29,110),1)
    else:
        # Preserve actual walk mask, but visually transform the old abstract rectangular dirt into a forestry worksite.
        organic([(240,249),(238,224),(241,201),(233,177),(233,155),(217,145),(203,137),(177,134),(155,141),(130,139)],29,49)
        organic([(239,155),(269,153),(306,158),(352,155),(389,148),(430,150),(467,157),(510,154),(551,148),(593,152)],34,52)
        organic([(573,160),(590,185),(602,213),(598,252),(604,290),(604,331),(596,350),(583,373),(530,369),(481,374),(426,370),(380,366),(331,373),(279,370),(261,349),(248,324),(244,288),(246,249)],31,52)
        for x in [441,460,479,498,517]:stroke(d,[(x,152),(x+7,162)],(189,163,93,150),2)
        # Gravel survey pad; trail remains open, hard equipment footprint stays blocked.
        polygon([(480,176),(546,177),(565,201),(544,284),(480,284),(470,227)],(54,53,43,82))
        for _ in range(100):
            x=r.randrange(128,620);y=r.randrange(120,410)
            if r.random()<.42:d.ellipse((x*S,y*S,(x+r.randint(1,3))*S,(y+1)*S),fill=(158,149,111,42))
    im=Image.alpha_composite(im,over)
    # Tonal direction: evening blue pines, warm isolated lamps, strong spatial emphasis.
    arr=np.asarray(im.convert('RGB'),dtype=np.float32);yy,xx=np.indices((h,w)); xx=xx/2; yy=yy/2
    vign=.91+.09*np.exp(-((xx-w/4)/(w/2))**2-((yy-h/4)/(h/2))**2)
    arr=arr*vign[:,:,None]*np.array([.91,1.01,1.07])+np.array([0,1,3])
    for x,y,rad,warm in ([(446,165,54,1),(36,165,52,.7),(252,64,35,.6),(606,166,50,.7)] if id=='road' else [(240,245,48,.65),(453,155,44,.8),(529,250,51,1),(580,365,42,.6)]):
        glow=np.exp(-((xx-x)**2+(yy-y)**2)/(rad**2))*warm
        arr+=glow[:,:,None]*np.array([26,16,0])
    Image.fromarray(np.clip(arr,0,255).astype('uint8')).save(OUT/f'reconstructed-{id}.webp','WEBP',quality=95,method=6)
for k in ['road','clearing']:outdoor(k)
files=sorted([*OUT.glob('threshold-*.png'),*OUT.glob('landmark-*.png'),*OUT.glob('route-*.png'),*OUT.glob('reconstructed-*.webp')]); manifest={p.relative_to(ROOT).as_posix():{'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'dimensions':Image.open(p).size,'provenance':'GreenKappa Labs, original procedural hand-authored drawing and existing first-party surface plates; no external game assets'} for p in files}
(ROOT/'data/overworld-composition-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('AUTHORED',len(files),'world assets')
