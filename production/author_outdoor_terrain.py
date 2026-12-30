"""Build deterministic presentation-only outdoor ground plates from original terrain art.
Collision, doors, points and tile topology remain the existing reference authority.
"""
from pathlib import Path
import json, hashlib, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/world/dressing'; OUT.mkdir(exist_ok=True)
maps=json.loads((ROOT/'data/reference.json').read_text())['maps']
tile=48
ATLAS=Image.open(ROOT/'assets/terrain_atlas.png').convert('RGB')
COORDS=json.loads((ROOT/'data/tiles.json').read_text())
records=[]
def noise(rng,h,w,step):
    field=rng.random((max(2,h//step+2),max(2,w//step+2)))
    return np.asarray(Image.fromarray((field*255).astype('uint8')).resize((w,h),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5
def texture(kind,rng,h,w):
    src=[]
    for i in range(4):
        x,y=COORDS[f'tile-{kind}-{i}']; src.append(np.asarray(ATLAS.crop((x*tile,y*tile,(x+1)*tile,(y+1)*tile)),dtype=np.float32))
    # Blend two independent staggered tile fields, eliminating repetitive checkerboards.
    result=np.empty((h,w,3),dtype=np.float32)
    alt=np.empty((h+tile,w+tile,3),dtype=np.float32)
    for y in range(0,h,tile):
        for x in range(0,w,tile):
            result[y:y+tile,x:x+tile]=src[rng.integers(0,4)]
    for y in range(0,h+tile,tile):
        for x in range(0,w+tile,tile):
            alt[y:y+tile,x:x+tile]=src[rng.integers(0,4)]
    return result*.84+alt[tile//2:tile//2+h,tile//2:tile//2+w]*.16
requested=sys.argv[1:] or ['road','clearing']
for idx,id in enumerate(requested):
    m=maps[id];w,h=m['width']*tile,m['height']*tile
    kinds=np.array([t.split('-')[1] for t in m['tiles']]).reshape(m['height'],m['width'])
    rng=np.random.default_rng(3082026+idx); yy,xx=np.indices((h,w),dtype=np.float32)
    broad=noise(rng,h,w,150);medium=noise(rng,h,w,52);fine=noise(rng,h,w,11)
    # Warp paint transition only, never the reference map. Wood/river use exact topology.
    warp_x=np.clip(xx+29*medium+11*fine,0,w-1);warp_y=np.clip(yy+29*broad+11*fine,0,h-1)
    weights=[]; layers=[]; masks={}
    for kind in sorted(set(kinds.flat)):
        area=np.repeat(np.repeat((kinds==kind).astype(np.float32),tile,axis=0),tile,axis=1)
        masks[kind]=area
        if kind=='wood': weight=area
        elif kind=='water':
            # Keep shallow-looking shoreline at the original bank, never turn water into land.
            weight=area
        else:
            softened=gaussian_filter(area,8.0)
            weight=map_coordinates(softened,[warp_y,warp_x],order=1,mode='nearest')
            for avoid in ('wood','water'):
                if avoid in kinds:weight*=1-np.repeat(np.repeat((kinds==avoid).astype(np.float32),tile,0),tile,1)
        weights.append(weight)
        art=texture(kind,rng,h,w)
        if kind=='pine':
            # Cooler moss and green undergrowth relieve the brown forest floor.
            art=art*.91+np.array([0,8,4],dtype=np.float32)
        elif kind=='gravel':art=art*.95+np.array([0,2,1],dtype=np.float32)
        layers.append(art)
    ws=np.stack(weights);ws/=np.maximum(ws.sum(axis=0),1e-5)
    rgb=np.sum(np.stack(layers)*ws[:,:,:,None],axis=0)
    rgb*=np.clip(1+broad[:,:,None]*.28+medium[:,:,None]*.16+fine[:,:,None]*.08,.68,1.27)
    if 'water' in masks:
        water=masks['water'].astype(bool);wood=masks.get('wood',np.zeros((h,w),dtype=np.float32)).astype(bool)
        # Shore highlights and deepening below banks add depth without inventing paths.
        distance=distance_transform_edt(water)
        edge=(np.exp(-distance/7)*water)[:,:,None]
        shallow=np.array([62,101,96],dtype=np.float32)
        rgb=rgb*(1-edge*.42)+shallow*edge*.42
        wet=water & ~wood
        ripple=(np.sin(xx*.095+np.sin(yy*.11)*1.1+medium*6)+np.sin(xx*.14+yy*.077))/2
        rgb+=wet[:,:,None]*ripple[:,:,None]*np.array([1.5,5,6])
    # Dampen hard obstacle shadows without obscuring legitimate walkable space.
    shade=np.zeros((h,w),dtype=np.float32)
    for o in m['obstacles']:
        if o['asset']!='fir':continue
        cx=(o['x']+o['w']/2)*tile;cy=(o['y']+o['h']*.6)*tile
        sx=max(33,o['w']*tile*.52);sy=max(24,o['h']*tile*.5)
        shade=np.maximum(shade,np.exp(-((xx-cx)/sx)**2-((yy-cy)/sy)**2)*.20)
    rgb*=1-shade[:,:,None]
    name=f'outdoor-{id}.webp'; p=OUT/name
    Image.fromarray(np.clip(rgb,0,255).astype(np.uint8),'RGB').save(p,'WEBP',quality=95,method=6)
    records.append({'map':id,'asset':f'assets/world/dressing/{name}','sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'dimensions':[w,h],'seed':3082026+idx,'source':'original terrain tile art + deterministic organic blend','referenceMaskSha256':hashlib.sha256(json.dumps(m['walk'],separators=(',',':')).encode()).hexdigest()})
manifest=ROOT/'data/outdoor-terrain-manifest.json'
prior=json.loads(manifest.read_text())['assets'] if manifest.exists() and len(sys.argv)>1 else []
prior=[r for r in prior if r['map'] not in requested]
manifest.write_text(json.dumps({'assets':prior+records,'authority':'presentation-only; original tile and walk data unchanged'},indent=2)+'\n')
