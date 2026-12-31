from pathlib import Path
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parents[2];src=Image.open(root/'assets/world/dressing/vox-reel-recorder.png').convert('RGBA')
out=root/'assets/world/motion';out.mkdir(exist_ok=True)
for name,box in [('left',(105,75,181,158)),('right',(188,61,264,141))]:
 c=src.crop(box);mask=Image.new('L',c.size,0);ImageDraw.Draw(mask).ellipse((2,2,c.width-3,c.height-3),fill=255);c.putalpha(mask);c.resize((84,84),Image.Resampling.LANCZOS).save(out/('reel-'+name+'.png'))
