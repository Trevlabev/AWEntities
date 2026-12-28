"""Reproduce four original battle stage derivatives from the archived atlas."""
from PIL import Image
from pathlib import Path
import argparse, hashlib, json
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def prepare(master, root):
    original = Image.open(master).convert('RGB')
    w,h=original.size
    assert w%2==0 and h%2==0
    entries=[]
    for index, name in enumerate(('lab','road','clearing','listening-gorge')):
        # Preserve composition and grounded clear space. Exclude the atlas divider;
        # crop only surplus bottom floor to align with native 5:3 battle stage.
        x=(index%2)*(w//2)+3; y=(index//2)*(h//2)+3
        width=(w//2)-6; height=round(width*3/5)
        box=(x,y,x+width,y+height)
        assert box[3]<=(index//2+1)*(h//2)-3
        art=original.crop(box).resize((960,576),Image.Resampling.LANCZOS)
        target=root/f'assets/encounter/arenas/battle-{name}.webp'
        art.save(target,'WEBP',quality=91,method=6)
        entries.append(dict(id=name,source_sha256=sha(master),crop=list(box),
                            runtime='res://'+str(target.relative_to(root)),runtime_sha256=sha(target),
                            dimensions=[960,576],provenance='Original first-party AI-assisted GreenKappa Labs field environment art'))
    (root/'data/field-arena-manifest.json').write_text(json.dumps(entries,indent=2)+'\n')
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('atlas',type=Path);ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[2]);args=ap.parse_args()
    prepare(args.atlas,args.root)
