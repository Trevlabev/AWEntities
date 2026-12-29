"""0.44 realm restoration: native old material family, new canonical topology.
No navigation changes. Broad mineral terraces, ivory void and deep layered edges
for Astral; genuine wet pavement and station architecture beneath Dark Place.
Reuses original project's production material primitives exactly."""
from pathlib import Path
import sys,json,hashlib,math,random
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from author_expedition_materials import *
BASE=Path(__file__).resolve().parents[2]
targets=['astral_archive','astral_gallery','astral_tribunal','dark_underpass','dark_signal_house','dark_lost_property']
def astral_new(key,m,i):
    w,h=m['width']*S,m['height']*S;mk=mask(m);rng=random.Random(1420+i)
    im=material(w,h,(211,214,205),1990+i,.68)
    fog=layer(w,h);d=ImageDraw.Draw(fog)
    for _ in range(42):
        x,y=rng.randrange(w),rng.randrange(h);r=rng.randint(90,245)
        d.ellipse((x-r,y-r,x+r,y+r),fill=(254,251,236,rng.randint(45,100)))
    im=alpha(im,fog.filter(ImageFilter.GaussianBlur(90)))
    far=layer(w,h);d=ImageDraw.Draw(far)
    for _ in range(36):
        x,y=rng.randrange(w),rng.randrange(h);size=rng.randint(20,140);depth=rng.randint(42,150)
        d.polygon([(x,y),(x+size,y-10),(x+size+depth//3,y+depth),(x+depth//3,y+depth+10)],fill=(114,119,113,rng.randint(12,48)))
    im=alpha(im,far.filter(ImageFilter.GaussianBlur(3)))
    sh=Image.new('L',(w,h));sh.paste(mk,(20,36));shadow=layer(w,h);shadow.paste((28,37,39,110),(0,0,w,h),sh)
    im=alpha(im,shadow.filter(ImageFilter.GaussianBlur(21)))
    for dy in range(51,0,-1):
        shift=Image.new('L',(w,h));shift.paste(mk,(0,dy));b=int(28+(51-dy)*.34)
        col=(b+7,b+11,b+9,255) if dy not in [7,18,38] else (115,104,80,255)
        im.paste(col,(0,0,w,h),shift)
    stone={'astral_archive':(44,49,47),'astral_gallery':(48,54,52),'astral_tribunal':(43,49,47)}[key]
    floor=masonry(w,h,stone,551+i,192,96);fd=ImageDraw.Draw(floor)
    gold=(132,115,79);dark=(28,35,33);cold=(131,145,130)
    def rings(cx,cy,radii,ink=gold):
        for radius in radii:
            r=radius*S;fd.ellipse((cx*S-r,cy*S-r*.52,cx*S+r,cy*S+r*.52),outline=ink,width=3)
    def axis(coords,ink=gold):
        fd.line([(round(x*S),round(y*S)) for x,y in coords],fill=ink,width=3)
    if key=='astral_archive':
        # Two inscriptions align to the same monumental central axial corridor.
        for x,y in [(8.5,13.5),(27.5,13.5),(18,9.5)]:rings(x,y,[1.65,2.5,3.35])
        axis([(18,0),(18,25)]);axis([(4,13.5),(32,13.5)])
        for x in [8.5,27.5]:axis([(x,5),(x,18)])
    elif key=='astral_gallery':
        # Two physically separate platforms and one non-walkable interval.
        rings(10.5,8.5,[1.35,2.35,3.15]);rings(7.5,18.5,[1.35,2.35]);rings(25.5,7.5,[1.6,2.6,3.6])
        axis([(10.5,3),(10.5,12.5),(36,12.5)]);axis([(7.5,12.5),(7.5,23)],cold);axis([(25.5,2),(25.5,20)])
    else:
        # Gold concentric apparatus, not a tiled tactical arena.
        rings(18.5,12.0,[2.2,4.1,6.2,8.5,10.4])
        axis([(18.5,2),(18.5,25)]);axis([(4,14.5),(34,14.5)])
        rings(7.5,14.5,[1.25,2.0]);rings(30.5,14.5,[1.25,2.0])
        for angle in np.linspace(0,math.tau,12,endpoint=False):
            x=18.5+8.5*math.cos(angle);y=12+8.5*.52*math.sin(angle)
            axis([(x,y),(x+.42*math.cos(angle),y+.27*math.sin(angle))],cold)
    for _ in range(300):
        x,y=rng.randrange(w),rng.randrange(h);fd.line((x,y,x+rng.randrange(2,10),y+1),fill=(82,88,79),width=1)
    floor.paste((134,121,88,255),(0,0,w,h),edge_mask(mk,7));floor.paste((38,43,41,255),(0,0,w,h),edge_mask(mk,3))
    im.paste(floor,(0,0),mk)
    return im.convert('RGB')
def dark_new(key,m,i):
    w,h=m['width']*S,m['height']*S;mk=mask(m);rng=random.Random(1820+i)
    outdoors=key=='dark_underpass'
    im=material(w,h,(21,27,32) if outdoors else (32,31,29),1770+i,1.2);d=ImageDraw.Draw(im)
    if outdoors:
        floor=material(w,h,(43,50,56),1830+i,2.1);fd=ImageDraw.Draw(floor)
        # Two service terraces separated by the rail trench, from the exact
        # original platform's railway bed: steel and timber, never new floor.
        for x in [17*S,20*S]:
            for y in range(3*S,h-2*S,40):d.rectangle((x-25,y,x+28,y+22),fill=(55,44,38))
            for xx in [x-14,x+15]:
                d.line((xx,3*S,xx,h-2*S),fill=(75,83,86),width=9);d.line((xx-2,3*S,xx-2,h-2*S),fill=(137,139,129),width=2)
        # Wet paving and worn curb, surface markings follow actual pavement.
        for _ in range(220):
            x,y=rng.randrange(w),rng.randrange(h);r=rng.randrange(8,44);fd.ellipse((x-r,y-2,x+r,y+3),fill=(52,63,70))
        for y in range(7*S,22*S,2*S):
            fd.rounded_rectangle((12*S+20,y,12*S+26,y+39),radius=2,fill=(118,108,83))
        for y in range(4*S,17*S,2*S):
            fd.rounded_rectangle((26*S,y,26*S+6,y+39),radius=2,fill=(118,108,83))
        # Actual warm localized light pools with horizontal wet reflections.
        for x,y in [(7,8),(11,18),(14,14),(27,7),(24,14)]:
            x,y=x*S,y*S;floor=fill_light(floor,x,y,120,88,(190,126,62,94))
            reflection=layer(w,h);rd=ImageDraw.Draw(reflection)
            for _ in range(55):
                xx=x+rng.randrange(-86,87);yy=y+rng.randrange(-15,130)
                rd.line((xx,yy,xx+rng.randrange(6,48),yy),fill=(191,135,75,rng.randrange(14,89)),width=rng.randrange(1,4))
            floor=alpha(floor,reflection.filter(ImageFilter.GaussianBlur(.9)))
        floor.paste((94,93,83,255),(0,0,w,h),edge_mask(mk,7))
    else:
        # Inherit the original station's amber/brown masonry and cutaway
        # architecture. Solid exterior darkness remains outside the walk mask.
        floor=masonry(w,h,(70,59,49) if key=='dark_signal_house' else (73,62,52),1830+i,96,72);fd=ImageDraw.Draw(floor)
        # Inlaid threshold bands and conduit runs visually support the puzzle.
        if key=='dark_signal_house':
            for pts,col in [([(7,8),(7,12),(15,12),(15,10)],(139,91,56)), ([(25,8),(25,12),(16,12),(16,10)],(102,130,127))]:
                fd.line([(x*S+24,y*S+24) for x,y in pts],fill=(38,34,29),width=11)
                fd.line([(x*S+24,y*S+24) for x,y in pts],fill=col,width=3)
        for y in range(m['height']):
            for x in range(m['width']):
                if not m['walk'][y*m['width']+x]:continue
                if y>0 and not m['walk'][(y-1)*m['width']+x]:
                    # Wall cast in empty collision space, not painted onto walking cells.
                    bx=x*S;by=y*S
                    d.rectangle((bx,by-40,bx+S,by-1),fill=(57,49,42),outline=(27,25,24),width=2)
                    d.rectangle((bx+3,by-36,bx+S-3,by-9),fill=(45,41,37),outline=(92,76,57),width=2)
                    d.line((bx,by-5,bx+S,by-5),fill=(111,89,63),width=3)
        pools=[(7,8),(25,8),(15,10),(15,20)] if key=='dark_signal_house' else [(7,4),(15,5),(9,9)]
        for x,y in pools:floor=fill_light(floor,x*S,y*S,135,95,(217,153,76,67))
        floor.paste((95,83,66,255),(0,0,w,h),edge_mask(mk,5))
    im.paste(floor,(0,0),mk)
    return im.convert('RGB')
manifest={'revision':'realm-restoration: same original palette and material recipe; exact canonical walk mask; no collision edits','original_reference':['floor-astral.webp','floor-astral-approach.webp','floor-astral-vault.webp','floor-dark-street.webp','floor-dark-station.webp','floor-dark-platform.webp'],'runtime':{}}
for i,k in enumerate(targets):
    im=astral_new(k,maps[k],i) if k.startswith('astral') else dark_new(k,maps[k],i)
    p=out/('floor-'+k.replace('_','-')+'.webp');im.save(p,quality=91,method=6)
    manifest['runtime'][str(p.relative_to(BASE))]={'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'size':im.size,'walk_cells':sum(maps[k]['walk'])}
(BASE/'data/realm-restoration-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
