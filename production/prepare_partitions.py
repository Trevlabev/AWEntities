"""Cutaway wall modules matched to existing first-party wall textures."""
from pathlib import Path
from PIL import Image,ImageDraw
R=Path(__file__).resolve().parents[1];O=R/'assets/world/dressing'
for family,source,col,trim in [('motel','wall-motel',(73,57,47),(159,129,86)),('bureau','wall-observation',(45,59,60),(122,134,120))]:
 a=Image.open(R/'assets/world'/f'{source}.png').convert('RGBA');a=a.crop(a.getchannel('A').getbbox()).resize((48,44),Image.Resampling.LANCZOS)
 for style in ['end','body']:
  im=Image.new('RGBA',(64,80));d=ImageDraw.Draw(im)
  d.polygon([(13,8),(31,3),(52,13),(52,63),(29,77),(13,67)],fill=col+(255,))
  # Place previously authored material inside the physical face, not a decorative sticker.
  mat=a.crop((4,5,44,43)).resize((30,52),Image.Resampling.LANCZOS);mask=Image.new('L',mat.size);ImageDraw.Draw(mask).polygon([(0,0),(29,4),(29,45),(0,51)],fill=255);im.paste(mat,(13,12),mask)
  d=ImageDraw.Draw(im);d.polygon([(13,8),(32,3),(53,13),(33,20)],fill=trim+(255,));d.line((13,8,33,20,53,13),fill='#332e28',width=2);d.polygon([(33,20),(53,13),(53,65),(33,77)],fill=tuple(int(v*.69) for v in col)+(255,));d.line((33,20,33,77),fill=trim+(255,),width=2);d.line((13,68,33,77,53,65),fill='#282d2c',width=3)
  if style=='body':d.line((35,24,51,18),fill='#69706b',width=1)
  im.save(O/f'partition-{family}-{style}.png')
for family,base,trim in [('motel',(73,57,47),(159,129,86)),('bureau',(45,59,60),(122,134,120))]:
 for direction in ['vertical','horizontal']:
  im=Image.new('RGBA',(48,48));d=ImageDraw.Draw(im)
  if direction=='vertical':
   d.rectangle((9,0,40,47),fill=base+(255,));d.rectangle((9,0,18,47),fill=trim+(255,));d.rectangle((19,0,22,47),fill='#342f28');d.rectangle((36,0,40,47),fill='#1e2423');d.line((22,0,22,47),fill='#84745e',width=1)
  else:
   d.rectangle((0,8,47,41),fill=base+(255,));d.rectangle((0,8,47,15),fill=trim+(255,));d.rectangle((0,37,47,41),fill='#202526');d.line((0,16,47,16),fill='#3a3630',width=2)
  im.save(O/f'partition-{family}-{direction}-body.png')
