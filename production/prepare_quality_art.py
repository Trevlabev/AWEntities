"""Build location-specific scene and prop derivatives from original private masters."""
from pathlib import Path
from PIL import Image, ImageOps
import hashlib,json
root=Path(__file__).resolve().parents[1]
masters=root/'production/source-masters/quality07'
props=['stanchion','plant','lamp','mail-shelf','wastebasket','archive-cart','luggage-rack','radiator','survey-cache','survey-sign','transformer','lockbox']
arenas=['relay','reservoir','annex','thirteen']
manifest=[]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def rec(kind,key,source,path,box):
 manifest.append(dict(kind=kind,id=key,source=str(source.relative_to(root)),sourceSha256=sha(source),asset=str(path.relative_to(root)),sha256=sha(path),crop=list(box),origin="Original generated GreenKappa Labs production candidate; no external art"))
src=masters/'decor-sheet.png';im=Image.open(src).convert('RGBA')
for i,key in enumerate(props):
 x,y=i%4,i//4;box=(round(x*im.width/4),round(y*im.height/3),round((x+1)*im.width/4),round((y+1)*im.height/3));crop=im.crop(box)
 a=crop.getchannel('A').point(lambda p:0 if p<24 else p)
 crop.putalpha(a);bbox=a.getbbox();assert bbox
 crop=crop.crop(bbox);assert min(crop.size)>60
 crop.thumbnail((184,184),Image.Resampling.LANCZOS)
 out=Image.new('RGBA',(200,200));out.alpha_composite(crop,((200-crop.width)//2,192-crop.height))
 path=root/'assets/world/dressing'/('decor-'+key+'.png');path.parent.mkdir(parents=True,exist_ok=True);out.save(path,optimize=True);rec('dressing',key,src,path,box)
src=masters/'arena-sheet.png';im=Image.open(src).convert('RGB')
for i,key in enumerate(arenas):
 x,y=i%2,i//2;box=(x*im.width//2,y*im.height//2,(x+1)*im.width//2,(y+1)*im.height//2);crop=im.crop(box)
 path=root/'assets/encounter/arenas'/('battle-'+key+'.webp');path.parent.mkdir(parents=True,exist_ok=True);crop.save(path,'WEBP',quality=94,method=6);rec('arena',key,src,path,box)
src=masters/'material-sheet.png';im=Image.open(src).convert('RGB')
for i,key in enumerate(['terrazzo','marble','epoxy','carpet','wood','archival']):
 x,y=i%3,i//3;box=(x*im.width//3,y*im.height//2,(x+1)*im.width//3,(y+1)*im.height//2);crop=im.crop(box)
 # Continuous orthographic room surfaces; marble preserves its inlaid
 # bands, other samples are fitted without aspect stretching.
 plate=crop.resize((960,576),Image.Resampling.LANCZOS) if key=='marble' else ImageOps.fit(crop,(960,576),Image.Resampling.LANCZOS)
 path=root/'assets/world/dressing'/('floor-'+key+'.webp');plate.save(path,'WEBP',quality=91,method=6);rec('floor',key,src,path,box)
(root/'data/quality-art-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('Prepared',len(manifest),'distinct derivatives')
