"""Original full-resolution character sheet derivatives.

Two idle and two walk-step production atlases are archived separately. Each
source cell is independently alpha-cropped, fitted at native 128x192, and
anchored on its feet. The original base look retains the exact original
walking master. Other looks use their own full-body painted step frames.
"""
import argparse, hashlib, json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

SIZE=(128,192)
DIRS=('down','left','right','up')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def color_hex(rgb):return '#'+''.join(f'{int(np.clip(v,0,255)):02x}' for v in rgb)
def crop_actor(sheet,row,col,step=False):
    w,h=sheet.size
    cell=sheet.crop((round(col*w/3),round(row*h/4),round((col+1)*w/3),round((row+1)*h/4))).convert('RGBA')
    a=np.asarray(cell.getchannel('A'))
    ys,xs=np.where(a>35)
    if len(ys)<1000:raise ValueError(f'Missing artwork {row}/{col}')
    box=(int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1))
    if box[0]<2 or box[1]<2 or box[2]>cell.width-2 or box[3]>cell.height-2:raise ValueError(f'Clipped artwork {row}/{col}: {box}')
    cut=cell.crop(box)
    # Fit to original 164 px visible body, retaining native proportions.
    k=min((162 if step else 164)/cut.height,116/cut.width)
    art=cut.resize((round(cut.width*k),round(cut.height*k)),Image.Resampling.LANCZOS)
    out=Image.new('RGBA',SIZE)
    out.alpha_composite(art,((128-art.width)//2,180-art.height))
    return out
def frame_ref(root,di,fr):
    return Image.open(root/f'assets/sprites/agent-walk-{DIRS[di]}-{fr}.png').convert('RGBA')
def alternate_step(frame,di):
    out=frame.copy()
    if di in (0,3):
        # Alternate the lower leg stride without flipping the character face,
        # hairstyle, jacket badge, or left/right asymmetrical head details.
        lower=frame.crop((0,122,128,192)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        # Blend seam only at trouser waist, never double alpha at shoes.
        a=np.asarray(out).copy();b=np.asarray(lower)
        for y in range(70):
            mix=min(1,y/8)
            if mix==1:a[122+y]=b[y]
            else:a[122+y]=np.uint8(np.rint(a[122+y].astype(float)*(1-mix)+b[y].astype(float)*mix))
        out=Image.fromarray(a,'RGBA')
    else:
        # Profile art retains the same stride silhouette; swap near/far
        # shading on the knees and boots to distinguish foot alternation.
        a=np.asarray(out).copy();yy,xx=np.indices((192,128))
        mask=(yy>122)&(a[:,:,3]>100)
        delta=np.where(xx<64,5,-5)*(np.clip((yy-125)/25,0,1))
        for c in range(3):a[:,:,c]=np.clip(a[:,:,c].astype(float)+delta*mask,0,255).astype('uint8')
        out=Image.fromarray(a,'RGBA')
    return out
def mask_and_refs(im,idx,di):
    a=np.asarray(im).astype(float);r,g,b,alpha=a.transpose(2,0,1);Y,X=np.indices((192,128))
    # Target head and torso separately. Front polygons reflect the eight
    # inspected source silhouettes; profile keeps face in the forward half.
    lum=(r+g+b)/3
    warm=(r-g>7)&(g-b>4)&(r-b>17)
    hair_top=[57,44,44,43,43,44,45,46][idx]
    side_limit=[72,76,77,45,94,66,76,73][idx]
    left_edge=[46,53,55,45,49,53,49,49][idx]
    right_edge=[82,81,81,83,80,80,82,80][idx]
    if di==0:
        zone=((Y<hair_top)|((Y<side_limit)&((X<left_edge)|(X>right_edge))))
        # The dark fringe crosses a small area of the central face.
        zone|=(Y<hair_top+8)&(lum<72)
        face=(Y>=hair_top-4)&(Y<86)&(X>=36)&(X<=92)
        # Blonde fringe overlaps the forehead, but not flesh on lower face.
        if idx==5:zone|=(Y<58)&(X<57)
    elif di==3:
        zone=(Y<[76,78,78,67,99,72,76,81][idx])
        face=(Y>=54)&(Y<79)&((X<44)|(X>84))&(~zone)
    else:
        forward=(X<66) if di==1 else (X>62)
        zone=(Y<hair_top-3)|((Y<side_limit+6)&(~forward))
        if idx in (1,2,4,5,6,7):zone|=(Y<hair_top+8)&(lum<78)
        face=(Y>=hair_top-6)&(Y<84)&forward
    light_cut=[88,75,80,40,70,85,72,38][idx]
    # A warm skin candidate in a controlled exterior hand window is safe.
    fle=(Y>=112)&(Y<=139)&((X<48)|(X>81))
    if di in (1,2):fle=(Y>=112)&(Y<=138)&(X>46)&(X<84)&warm&(r-b>28)
    skin=warm&(lum>light_cut)&((face&(~zone))|fle)&(alpha>40)
    # Color mask rejects background alpha and keeps black outlines neutral.
    hair=zone&(~skin)&(alpha>40)&(lum>24)
    # Gold hair is not skin. Eyes, brow, lips and neck shading remain original.
    # Shirt visible on front only; jacket includes sleeves with hand mask.
    shirt=(di==0)&(Y>=84)&(Y<=125)&(X>=57)&(X<=71)&(alpha>40)&(~skin)&(~hair)
    # exclude brass badge and high-contrast accents, retain clothing shading.
    jacket=(Y>=73)&(Y<=128)&(alpha>40)&(~skin)&(~shirt)&(~hair)&(r-b<30)&(lum>25)
    eye=np.zeros_like(lum)
    if di!=3:
        # author small pigment-only points, avoiding eyebrows and white.
        if di==0:exs=[(54,62),(73,62)] if idx==0 else [(55,54),(72,54)]
        else:exs=[(45,54)] if di==1 else [(82,54)]
        for ex,ey in exs:
            zone=((X-ex)**2/8+(Y-ey)**2/5<1)
            eye=np.maximum(eye,zone&(lum<100)&(~hair)&(alpha>100))
    masks=[skin,hair,jacket,eye,shirt]
    return [np.asarray(x,dtype=np.uint8)*255 for x in masks],a
def overlay_for(im,idx,di,style):
    o=Image.new('RGBA',SIZE);d=ImageDraw.Draw(o)
    # Shape anchored on actual head / eye station; rear view intentionally
    # suppresses spectacles instead of drawing across hair.
    if style in (1,2) and di!=3:
        pts=([(54,62),(73,62)] if idx==0 else [(55,54),(72,54)]) if di==0 else ([(45,59 if idx==0 else 54)] if di==1 else [(82,59 if idx==0 else 54)])
        for x,y in pts:
            box=(x-7,y-5,x+7,y+5)
            if style==1:d.rounded_rectangle(box,radius=2,outline=(25,25,29,240),width=2)
            else:d.ellipse(box,outline=(25,25,29,240),width=2)
            d.line((x-4,y-4,x-1,y-4),fill=(175,185,180,160),width=1)
        if di==0:
            y=pts[0][1];d.line((62,y,65,y),fill=(25,25,29,240),width=2)
    elif style==3:
        x=86 if di in (0,3) else 72 if di==1 else 56
        d.ellipse((x-2,61,x+2,65),fill=(197,157,78,235),outline=(36,34,32,255))
    elif style==4 and di!=3:
        x=75 if di==0 else 42 if di==1 else 85
        d.line((x,61,x+3,65),fill=(124,62,59,220),width=2)
    arr=np.asarray(o).copy();arr[:,:,3]=np.minimum(arr[:,:,3],np.asarray(im.getchannel('A')))
    return Image.fromarray(arr,'RGBA')
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('idle1',type=Path);parser.add_argument('idle2',type=Path)
    parser.add_argument('step1',type=Path);parser.add_argument('step2',type=Path)
    parser.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[2])
    opt=parser.parse_args();root=opt.root
    ids=[opt.idle1,opt.idle2];steps=[opt.step1,opt.step2]
    idle=[Image.open(p) for p in ids];walk=[Image.open(p) for p in steps]
    assert all(x.mode=='RGBA' for x in idle+walk)
    meta=root/'data/recruit-appearance.json';manifest=json.loads(meta.read_text())
    outdir=root/'assets/recruit/sprites'
    manifest['spriteFrame']=[128,192];manifest['spriteAtlasSources']=[sha(p) for p in ids+steps]
    preview=Image.new('RGB',(768,8*210),'#35444a')
    for i,base in enumerate(manifest['bases']):
        atlas=Image.new('RGBA',(512,768));mask=Image.new('RGB',atlas.size);detail=Image.new('RGB',atlas.size)
        accessories={j:Image.new('RGBA',atlas.size) for j in range(1,5)}
        samples=[[] for _ in range(5)]
        for di,col in enumerate([0,1,1,2]):
            still=crop_actor(idle[i//4],i%4,col)
            step=crop_actor(walk[i//4],i%4,col,True)
            if di==2:still=still.transpose(Image.Transpose.FLIP_LEFT_RIGHT);step=step.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            frames=[still,step,still,alternate_step(step,di)]
            if i==0:frames=[frame_ref(root,di,f) for f in range(4)]
            for fr,frame in enumerate(frames):
                masks,arr=mask_and_refs(frame,i,di);xy=(fr*128,di*192)
                atlas.alpha_composite(frame,xy)
                mask.paste(Image.fromarray(np.dstack(masks[:3]),'RGB'),xy)
                detail.paste(Image.fromarray(np.dstack((masks[3],masks[4],np.zeros_like(masks[0]))),'RGB'),xy)
                for j in range(5):
                    pixels=arr[masks[j]>0,:3]
                    if len(pixels):samples[j].append(pixels)
                for style in accessories:accessories[style].alpha_composite(overlay_for(frame,i,di,style),xy)
            if di in (0,1,3):
                px=(0,2,4)[[0,1,3].index(di)]*128
                preview.paste(frames[0],(px,i*210),frames[0]);preview.paste(frames[1],(px+128,i*210),frames[1])
        for j,o in accessories.items():o.save(outdir/f'{i}-accessory-{j}.png')
        atlas.save(outdir/f'{i}.png');mask.save(outdir/f'{i}-mask.png');detail.save(outdir/f'{i}-details.png')
        for name,pool in zip(['skin','hair','jacket','eyes','shirt'],samples):
            if pool and sum(len(x) for x in pool)>4:base['sprite'][name]=color_hex(np.median(np.concatenate(pool),axis=0))
    meta.write_text(json.dumps(manifest,indent=2)+'\n')
    preview.save(root/'production/recruit/hires-preview.png')
if __name__=='__main__':main()
