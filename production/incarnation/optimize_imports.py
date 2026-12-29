"""Apply proven .96 color-atlas import profile; preserve alpha, do not touch masks or detail layers."""
from pathlib import Path
root=Path(__file__).resolve().parents[2]
paths=[]
for sub in ('assets/incarnation/anima','assets/incarnation/ritual','assets/synthesis/persona/expressions'):
 paths.extend((root/sub).glob('*.webp.import'))
for f in paths:
 if f.name=="recoil.webp.import":continue
 text=f.read_text().replace('compress/mode=0','compress/mode=1').replace('compress/lossy_quality=0.7','compress/lossy_quality=0.96')
 assert 'compress/mode=1\n' in text and 'compress/lossy_quality=0.96\n' in text
 f.write_text(text)
print('applied proven high-quality atlas import to',len(paths),'color textures')
