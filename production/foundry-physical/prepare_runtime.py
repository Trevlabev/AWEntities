from PIL import Image,ImageOps,ImageDraw,ImageFont
from pathlib import Path
import hashlib,json
p=Path(__file__).parent
src=p/'renders';dest=p/'integration/assets/world/dressing';dest.mkdir(parents=True,exist_ok=True)
rows=[]
for path in sorted(src.glob('*.png')):
 im=Image.open(path).convert('RGBA');a=im.getchannel('A');bbox=a.point(lambda x:255 if x>12 else 0).getbbox();assert bbox
 # Same transparent four-pixel breathing room all sides; same foot anchor ratio.
 crop=im.crop(bbox);crop.thumbnail((440,440),Image.Resampling.LANCZOS)
 result=Image.new('RGBA',(crop.width+8,crop.height+8));result.paste(crop,(4,4))
 out=dest/('foundry-'+path.name);result.save(out,optimize=True)
 master=p/'source'/path.with_suffix('.blend').name
 assert master.is_file()
 def h(a):return hashlib.sha256(a.read_bytes()).hexdigest()
 rows.append({'id':path.stem,'source':str(master.relative_to(p)),'source_sha256':h(master),'render':str(path.relative_to(p)),'render_sha256':h(path),'runtime':str(out.relative_to(p)),'runtime_sha256':h(out),'size':list(result.size),'runtime_bytes':out.stat().st_size,'alpha_bbox':list(result.getchannel('A').getbbox()),'provenance':'Original first-party procedural Blender model and materials, GreenKappa Labs; no external art.'})
sheet=Image.new('RGB',(1080,((len(rows)+2)//3)*280),(31,32,35));d=ImageDraw.Draw(sheet)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',13)
for i,r in enumerate(rows):
 im=Image.open(p/r['runtime']).convert('RGBA');im.thumbnail((260,218),Image.Resampling.LANCZOS)
 x=(i%3)*360; y=(i//3)*280
 sheet.paste(im,(x+(360-im.width)//2,y+5+(218-im.height)//2),im)
 d.text((x+16,y+231),r['id'],fill='white',font=font)
 tiny=Image.open(p/r['runtime']).convert('RGBA');tiny.thumbnail((36,36),Image.Resampling.LANCZOS)
 sheet.paste(tiny,(x+6,y+252),tiny)
 d.text((x+46,y+256),'36 px game-scale sample',fill='#b8c2cc',font=font)
sheet.save(p/'contact-sheet.jpg',quality=94)
(p/'manifest.json').write_text(json.dumps({'source_baseline':'c913cb79ea92e38e5cb71d0474f26b046763c18a','visual_role':'Presentation only; no canonical state changes.','camera':'orthographic 26.565° downward, slight lateral view','artifacts':rows},indent=2)+'\n')
print('Prepared',len(rows),'runtime derivatives')
