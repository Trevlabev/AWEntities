from PIL import Image
import pathlib,numpy as np,json,hashlib
from scipy.ndimage import label
base=pathlib.Path(__file__).resolve().parents[2];dest=base/"assets/sprites/carrier";dest.mkdir(exist_ok=True)
import sys
master=pathlib.Path(sys.argv[1]);im=Image.open(master).convert('RGBA');w,h=im.size
cells=[('manifest',(0,0,w//2,h//2)),('alert',(w//2,0,w,h//2)),('inversion',(0,h//2,w//2,h)),('quiet',(w//2,h//2,w,h))]
crops=[]
for name,box in cells:
 q=im.crop(box);a=np.array(q);ids,n=label(a[:,:,3]>20);counts=np.bincount(ids.ravel());counts[0]=0
 keep=np.where(counts>=24)[0];mask=np.isin(ids,keep);a[:,:,3]=np.where(mask,a[:,:,3],0)
 q=Image.fromarray(a);rect=q.getchannel('A').getbbox();assert rect
 q=q.crop(rect);crops.append((name,q,box,rect));print(name,q.size,rect)
factor=min(1,560/max(q.width for _,q,_,_ in crops),460/max(q.height for _,q,_,_ in crops))
rows={}
for name,q,box,rect in crops:
 q=q.resize((round(q.width*factor),round(q.height*factor)),Image.Resampling.LANCZOS)
 canvas=Image.new('RGBA',(600,512));canvas.alpha_composite(q,((600-q.width)//2,476-q.height));out=dest/(name+'.png');canvas.save(out,optimize=True);rows[name]={'path':str(out.relative_to(base)),'size':[600,512],'source_cell':box,'source_bounds':rect,'sha256':hashlib.sha256(out.read_bytes()).hexdigest()}
json.dump({'entity':'AWE-064','master_sha256':hashlib.sha256(master.read_bytes()).hexdigest(),'master_dimensions':im.size,'source':'first-party generated encounter-form poses based on existing approved sprite and supplied concept','common_foot_baseline':476,'variant':'Carrier Convergence','frames':rows},open(base/'data/carrier-convergence-art.json','w'),indent=2)
print('all four frame crops share one scale and foot baseline')
