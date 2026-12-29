from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import json,hashlib
r=Path(__file__).parent;dest=r/'integration/assets/world/dressing';dest.mkdir(parents=True,exist_ok=True)
spec={
 'inez-postcard':('guest-postcard',(128,96)), 'inez-bus-schedule':('guest-bus-schedule',(128,112)),
 'cal-disconnected-lead':('guest-power-lead',(112,88)), 'noor-folded-bird':('guest-bird',(128,112)),
 'noor-breakfast-receipt':('guest-breakfast-receipt',(100,108)), 'inez-empty-sleeve':('aftercare-empty-sleeve',(128,96)),
 'noor-folded-note':('aftercare-folded-note',(128,112)), 'cal-cassette-case':('aftercare-cassette-case',(128,96)),
 'mara-enamel-dish':('key-enamel-tray',(220,128)), 'motel-key-xiii':('key-thirteen',(96,120)),
 'operations-field-report':('field-board-report',(106,76)), 'operations-june-return-slip':('field-board-return-slip',(82,55)),
}
items=[]
for name,(semantic,(w,h)) in spec.items():
 path=r/'renders'/f'{name}.png';source=r/'source'/f'{name}.blend';im=Image.open(path).convert('RGBA')
 crop=im.crop(im.getchannel('A').point(lambda x:255 if x>12 else 0).getbbox())
 if name=='motel-key-xiii':crop=crop.transpose(Image.Transpose.ROTATE_270)
 n=max(1,420//max(w,h));size=(w*n,h*n)
 crop.thumbnail((size[0]-12,size[1]-12),Image.Resampling.LANCZOS)
 frame=Image.new('RGBA',size);frame.paste(crop,((size[0]-crop.width)//2,(size[1]-crop.height)//2))
 out=dest/('keepsake-'+name+'.png');frame.save(out,optimize=True)
 sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
 items.append({'id':name,'semantic_key':semantic,'aspect_source':list((w,h)),'source':str(source.relative_to(r)),'source_sha256':sha(source),'render':str(path.relative_to(r)),'render_sha256':sha(path),'runtime':str(out.relative_to(r)),'runtime_sha256':sha(out),'size':list(size),'runtime_bytes':out.stat().st_size,'alpha_bbox':list(frame.getchannel('A').getbbox()),'provenance':'Original GreenKappa Labs Blender geometry and physically printed detail. No external art.'})
(r/'manifest.json').write_text(json.dumps({'source_baseline':'b900dfc63a882722745836d11d4576ab58089fc9','assets':items},indent=2)+'\n')
w,h=1200,900;sheet=Image.new('RGB',(w,h),(35,37,41));d=ImageDraw.Draw(sheet);font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',14)
for i,a in enumerate(items):
 im=Image.open(r/a['runtime']);im.thumbnail((250,226));x=i%4*300;y=i//4*300;sheet.paste(im,(x+(300-im.width)//2,y+6+(226-im.height)//2),im);d.text((x+10,y+240),a['id'],fill='white',font=font)
 tiny=Image.open(r/a['runtime']);tiny.thumbnail((42,42));sheet.paste(tiny,(x+12,y+261),tiny);d.text((x+61,y+269),'actual sprite scale',fill='#cbd4d8',font=font)
sheet.save(r/'contact-sheet.jpg',quality=96)
print('Prepared',len(items),'runtime derivatives')
