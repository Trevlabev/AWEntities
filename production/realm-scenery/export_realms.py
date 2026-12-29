from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import numpy as np,hashlib,json,sys
root=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path(__file__).resolve().parent
src=root/'sources';out=root/'runtime';out.mkdir(exist_ok=True)
specs={
 'astral-landmarks.png':[('astral-archive-megalith',(0,0,656,578)),('astral-observation-megalith',(656,0,1312,578)),('astral-tribunal-megalith',(0,578,646,1199)),('astral-suspended-terraces',(646,578,1312,1199))],
 'dark-architecture.png':[('dark-window-arcade',(0,0,701,613)),('dark-alley-retaining-wall',(701,0,1278,613)),('dark-waiting-interior',(0,613,656,1230)),('dark-underpass-retaining-wall',(656,613,1278,1230))]
}
rows=[]
for name,assets in specs.items():
 master=Image.open(src/name).convert('RGBA')
 for key,box in assets:
  im=master.crop(box);ar=np.array(im);ar[:,:,3][ar[:,:,3]<10]=0;im=Image.fromarray(ar)
  im=im.crop(im.getchannel('A').getbbox());im.thumbnail((700,700),Image.Resampling.LANCZOS)
  p=out/('realm-'+key+'.png');im.save(p,optimize=True);rows.append({'asset':p.name,'source':name,'sourceSHA256':hashlib.sha256((src/name).read_bytes()).hexdigest(),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'size':list(im.size),'provenance':'original generated GreenKappa Labs','status':'runtime derivative; integration pending'})
(root/'asset-manifest.json').write_text(json.dumps(rows,indent=2))
sheet=Image.new('RGB',(1200,660),(35,39,43));d=ImageDraw.Draw(sheet);f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',13)
for i,r in enumerate(rows):
 im=Image.open(out/r['asset']).convert('RGBA');im.thumbnail((284,275));x=i%4*300;y=i//4*330;sheet.paste(im,(x+(300-im.width)//2,y+10),im);d.text((x+8,y+294),r['asset'].removeprefix('realm-'),font=f,fill=(227,224,210))
sheet.save(root/'contact.jpg',quality=92)
