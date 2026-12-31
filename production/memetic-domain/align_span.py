"""Projection calibration of user-provided VOX bridge and actual chasm plate."""
from pathlib import Path
from PIL import Image, ImageFilter, ImageEnhance
import numpy as np
R=Path(__file__).resolve().parents[2]; A=R/'assets/world/dressing'
im=Image.open(A/'vox-bridge-module.png').convert('RGBA'); w,h=im.size
# VOX render has inclined longitudinal axis. Shear vertical projection
# while keeping posts vertical, so the horizontal native walk cells align.
s=.49
bridge=im.transform((w,int(h+s*w)),Image.Transform.AFFINE,(1,0,0,-s,1,0),resample=Image.Resampling.BICUBIC)
bridge=bridge.crop(bridge.getbbox());bridge.save(A/'memetic-span-aligned.png')
floor=Image.open(A/'floor-memetic-interior.webp').convert('RGB')
W,H=240,192
# The rendered void is the underside of the original source-derived slate,
# with pressure-lit mineral ledges at both banks (not an abstract line).
src=floor.crop((15*48,11*48,20*48,15*48)).resize((W,H))
rgb=np.asarray(src,dtype=np.float32)
rng=np.random.default_rng(22);Y,X=np.indices((H,W))
n=np.asarray(Image.fromarray((rng.random((13,15))*255).astype('uint8')).resize((W,H),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5
dist=np.minimum(X,W-1-X);edge=np.exp(-dist/8.)
strata=(.65+.35*np.sin((Y+X*.3+n*12)/3.7))
out=rgb*(.10+.18*edge[:,:,None])+np.array([10,3,8])
out+=edge[:,:,None]*strata[:,:,None]*np.array([65,27,25])
out+=np.maximum(0,n+.1)[:,:,None]*np.array([10,4,8])
gap=Image.fromarray(np.clip(out,0,255).astype('uint8'),'RGB')
gap.save(A/'floor-memetic-span-closed.webp',quality=95)
floor.paste(gap,(15*48,11*48));floor.save(A/'floor-memetic-interior.webp',quality=95,method=6)
