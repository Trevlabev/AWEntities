"""Apply the measured quality 0.96 import profile to ANIMA color atlases only.

Do not apply to VITALIS palette masks, materials or source masters. Run after
Godot's first editor import, then re-import. Original WebP bytes are untouched.
"""
from pathlib import Path
root=Path(__file__).resolve().parents[2]
files=list((root/'assets/kinesis_iii/anima').glob('*.webp.import'))
assert len(files)==144, f'Expected 144 original animation sheets; got {len(files)}'
for p in files:
    text=p.read_text().replace('compress/mode=0','compress/mode=1').replace('compress/lossy_quality=0.7','compress/lossy_quality=0.96')
    assert 'compress/mode=1\n' in text and 'compress/lossy_quality=0.96\n' in text
    p.write_text(text)
print(f'Applied measured high-quality ANIMA profile to {len(files)} imports.')
