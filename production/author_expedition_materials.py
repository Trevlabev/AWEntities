"""Original scene-specific material plates. Pixels follow canonical walk masks.
No movement, object or encounter data is modified. Deterministic source."""
from pathlib import Path
import json, math, random, hashlib
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
root=Path(__file__).resolve().parents[1]
maps=json.loads((root/'data/reference.json').read_text())['maps']
out=root/'assets/world/dressing'
S=48
def layer(w,h):return Image.new('RGBA',(w,h))
def lightfield(w,h,seed):
    rng=np.random.default_rng(seed)
    fine=rng.normal(0,1,(h,w))
    coarse=Image.fromarray(rng.integers(0,256,(max(3,h//43),max(3,w//43)),dtype=np.uint8)).resize((w,h),Image.Resampling.BICUBIC)
    return fine*2.4+(np.asarray(coarse).astype(float)-128)*.033
def material(w,h,col,seed,strength=1):
    f=lightfield(w,h,seed)*strength
    a=np.clip(np.asarray(col)[None,None,:]+f[:,:,None],0,255).astype(np.uint8)
    return Image.fromarray(a,'RGB').convert('RGBA')
def alpha(im,overlay):return Image.alpha_composite(im,overlay)
def mask(m):
    a=np.array(m['walk'],dtype=np.uint8).reshape((m['height'],m['width']))*255
    return Image.fromarray(a).resize((m['width']*S,m['height']*S),Image.Resampling.NEAREST)
def fill_light(im, x,y,rx,ry,color):
    w,h=im.size;l=layer(w,h);d=ImageDraw.Draw(l)
    d.ellipse((x-rx,y-ry,x+rx,y+ry),fill=color)
    return alpha(im,l.filter(ImageFilter.GaussianBlur(max(7,int(min(rx,ry)*.28)))))
def edge_mask(m,r):
    return Image.fromarray(np.maximum(0,np.asarray(m).astype('int16')-np.asarray(m.filter(ImageFilter.MinFilter(r))).astype('int16')).astype('uint8'))
def masonry(w,h,c,seed,tw,th):
    im=material(w,h,c,seed,1.55);d=ImageDraw.Draw(im);rng=random.Random(seed)
    for y in range(-th,h,th):
        for x in range(-tw,w,tw):
            x+=tw//2 if (y//th)&1 else 0
            v=rng.randint(-9,9);base=tuple(max(0,min(255,i+v)) for i in c)
            d.rectangle((x+1,y+1,x+tw-2,y+th-2),outline=tuple(i+8 for i in base),width=1)
            d.line((x,y+th-1,x+tw,y+th-1),fill=tuple(max(0,i-19) for i in base),width=2)
            if rng.random()<.2:
                d.line((x+tw//3,y+4,x+tw//3+11,y+th//2,x+tw//2+3,y+th-4),fill=tuple(max(0,i-12) for i in base),width=1)
    return im
def astral(key,m,i):
    w,h=m['width']*S,m['height']*S;mk=mask(m);rng=random.Random(920+i)
    # Pale depth field with distant, near-invisible architecture casting long soft shadows.
    im=material(w,h,(211,214,205),990+i,.68)
    fog=layer(w,h);d=ImageDraw.Draw(fog)
    for _ in range(32):
        x,y=rng.randrange(w),rng.randrange(h);r=rng.randint(85,250)
        d.ellipse((x-r,y-r,x+r,y+r), fill=(254,251,236,rng.randint(45,100)))
    im=alpha(im,fog.filter(ImageFilter.GaussianBlur(90)))
    distant=layer(w,h);d=ImageDraw.Draw(distant)
    for _ in range(25):
        x,y=rng.randrange(w),rng.randrange(h);size=rng.randint(12,130);depth=rng.randint(42,120)
        d.polygon([(x,y),(x+size,y-10),(x+size+depth//3,y+depth),(x+depth//3,y+depth+10)],fill=(114,119,113,rng.randint(12,48)))
    im=alpha(im,distant.filter(ImageFilter.GaussianBlur(3)))
    shadow=layer(w,h);sh=Image.new('L',(w,h));sh.paste(mk,(20,36));shadow.paste((28,37,39,110),(0,0,w,h),sh)
    im=alpha(im,shadow.filter(ImageFilter.GaussianBlur(21)))
    # A 3D cross section of each suspended walkable terrace: apparent weight and layered bevels.
    for dy in range(51,0,-1):
        shift=Image.new('L',(w,h));shift.paste(mk,(0,dy))
        b=int(34+(51-dy)*.39)
        col=(b+7,b+11,b+9,255)
        if dy in [7,18,38]:col=(115,104,80,255)
        im.paste(col,(0,0,w,h),shift)
    stone=(59,63,59) if key=='astral_approach' else (43,49,47) if key=='astral' else (62,68,64)
    floor=masonry(w,h,stone,501+i,144,84)
    # Large inlaid bands, never faux UI outlines.
    fd=ImageDraw.Draw(floor)
    cx=w//2;cy=(18*S if key=='astral_approach' else 8*S if key=='astral' else 7*S)
    for r in [79,138,202]:
        fd.ellipse((cx-r,cy-r//2,cx+r,cy+r//2),outline=(130,113,74),width=3)
    fd.line((cx,0,cx,h),fill=(132,115,79),width=3)
    for x in (cx-8,cx+8):fd.line((x,0,x,h),fill=(29,35,34),width=2)
    for _ in range(260):
        x,y=rng.randrange(w),rng.randrange(h);q=rng.randrange(2,10)
        fd.line((x,y,x+q,y+1),fill=(88,91,80),width=1)
    floor.paste((134,121,88,255),(0,0,w,h),edge_mask(mk,7))
    floor.paste((38,43,41,255),(0,0,w,h),edge_mask(mk,3))
    im.paste(floor,(0,0),mk)
    return im.convert('RGB')
def dark(key,m,i):
    w,h=m['width']*S,m['height']*S;mk=mask(m);rng=random.Random(820+i)
    street=key=='dark_street';station=key=='dark_station'
    if street:
        im=material(w,h,(22,27,32),i+70,1.1);d=ImageDraw.Draw(im)
        # Distinct roofs and back alleys. Active frontage art is y-sorted separately.
        for bx in range(0,w,5*S):
            if 14*S<bx<19*S:continue
            y=rng.randint(18,42);ex=min(w-5,bx+5*S-15);ey=6*S
            if ex<=bx+6:continue
            d.rectangle((bx+8,y,ex,ey),fill=(19,24,29),outline=(57,54,50),width=5)
            d.rectangle((bx+18,y+12,ex-9,ey-15),fill=(35,38,41),outline=(71,65,57),width=3)
            for yy in range(y+24,ey-15,12):d.line((bx+24,yy,ex-16,yy),fill=(42,43,45),width=1)
            for vx in [bx+48,ex-46]:d.rectangle((vx,y+34,vx+18,y+65),fill=(58,57,54),outline=(17,22,26),width=3)
        floor=material(w,h,(43,50,56),i+130,2.1);fd=ImageDraw.Draw(floor)
        # The sidewalks and curb separate a broad wet roadway from buildings.
        for lo,hi in [(4*S,7*S),(27*S,30*S)]:
            fd.rectangle((lo,7*S,hi,18*S),fill=(65,67,65))
            fd.line((hi if lo<10*S else lo,7*S,hi if lo<10*S else lo,18*S),fill=(112,108,94),width=5)
            for y in range(7*S,18*S,33):fd.line((lo,y,hi,y),fill=(49,54,54),width=2)
        for y in range(8*S,19*S,2*S):fd.rounded_rectangle((w//2-3,y,w//2+3,y+43),radius=2,fill=(132,117,86))
        for _ in range(150):
            x,y=rng.randrange(w),rng.randrange(h);r=rng.randint(6,36)
            fd.ellipse((x-r,y-2,x+r,y+3),fill=(53,63,70))
        for x,y in [(7*S,10*S),(25*S,9*S),(17*S,6*S),(6*S,14*S),(30*S,13*S)]:
            floor=fill_light(floor,x,y,105,75,(193,134,66,85))
            reflection=layer(w,h);rd=ImageDraw.Draw(reflection)
            for k in range(45):
                xx=x+rng.randrange(-74,75);yy=y+rng.randrange(-12,140);length=rng.randint(6,45)
                rd.line((xx,yy,xx+length,yy),fill=(191,135,75,rng.randint(18,90)),width=rng.randint(1,3))
            floor=alpha(floor,reflection.filter(ImageFilter.GaussianBlur(.9)))
    elif station:
        im=material(w,h,(36,36,34),i+70,1.3);d=ImageDraw.Draw(im)
        # Full-height cutaway wall: a station facade with paneled plaster, columns and arched glass.
        d.rectangle((0,9,w,3*S-1),fill=(59,53,45))
        for x in range(0,w,4*S):
            d.rounded_rectangle((x+20,18,x+4*S-20,115),radius=26,fill=(29,37,41),outline=(119,99,72),width=7)
            for xx in (x+4*S//2,):d.line((xx,23,xx,108),fill=(119,99,72),width=4)
            d.line((x+25,70,x+4*S-25,70),fill=(108,91,69),width=3)
            d.rectangle((x+2,0,x+15,3*S),fill=(95,77,58))
            d.rectangle((x+5,0,x+9,3*S),fill=(132,106,73))
        d.rectangle((0,3*S-16,w,3*S),fill=(100,78,56))
        floor=masonry(w,h,(75,63,52),i+130,72,72)
        fd=ImageDraw.Draw(floor)
        for y in [4*S,14*S]:
            fd.rectangle((2*S,y,w-2*S,y+10),fill=(99,77,56))
            fd.line((2*S,y+4,w-2*S,y+4),fill=(132,105,61),width=2)
        for xy in [(9*S,7*S),(19*S,7*S),(15*S,11*S)]:
            floor=fill_light(floor,*xy,140,87,(224,161,77,70))
    else:
        im=material(w,h,(21,29,34),i+70,1.2);d=ImageDraw.Draw(im)
        # Rail bed lies entirely behind the platform. Empty dark tunnel beyond.
        for y in [2*S,4*S,5*S]:
            for x in range(0,w,40):
                d.rectangle((x,y-13,x+22,y+39),fill=(62,46,39))
            for yy in (y,y+27):
                d.line((0,yy,w,yy),fill=(76,84,87),width=9)
                d.line((0,yy-2,w,yy-2),fill=(150,145,132),width=2)
        floor=masonry(w,h,(66,71,72),i+130,96,48)
        fd=ImageDraw.Draw(floor)
        fd.rectangle((5*S,7*S,w-4*S,7*S+13),fill=(175,137,66))
        for x in range(5*S,w-4*S,17):fd.ellipse((x,7*S+2,x+6,7*S+8),fill=(97,80,47))
        for x,y in [(8*S,10*S),(16*S,9*S),(25*S,10*S)]:floor=fill_light(floor,x,y,145,89,(179,132,77,65))
    # preserve collision boundary, but do not draw heavy debug lines.
    # Benches and kiosks occupy solid floor, not literal voids. Keep the
    # movement mask unchanged, but paint the material underneath furniture.
    visual=mk.copy();vd=ImageDraw.Draw(visual)
    if station:vd.rectangle((2*S,3*S,28*S-1,17*S-1),fill=255)
    if street:
        vd.rectangle((4*S,8*S,31*S-1,18*S-1),fill=255)
        # Paved pedestrian islands beneath the foreground kiosks.
        for lo,hi in [(7,12),(21,28)]:
            vd.rectangle((lo*S,15*S,hi*S-1,18*S-1),fill=255)
    floor.paste((93,89,75,255),(0,0,w,h),edge_mask(visual,5))
    im.paste(floor,(0,0),visual)
    return im.convert('RGB')
if __name__ == '__main__':
    keys=['astral_approach','astral','astral_vault','dark_street','dark_station','dark_platform']
    manifest=root/'data/realm-art-manifest.json';j=json.loads(manifest.read_text())
    for i,k in enumerate(keys):
        im=astral(k,maps[k],i) if k.startswith('astral') else dark(k,maps[k],i)
        p=out/('floor-'+k.replace('_','-')+'.webp');im.save(p,quality=91,method=6)
        j['runtime'][str(p.relative_to(root))]=hashlib.sha256(p.read_bytes()).hexdigest()
    j['materialRevision']='Deterministic original paving, weathered facades, rails, reflections, and layered suspended terraces; same six canonical walk masks.'
    manifest.write_text(json.dumps(j,indent=2)+'\n')
