"""Preserve distinct original field-entity identities. Native action textures only."""
from pathlib import Path
from PIL import Image
import json,hashlib,argparse
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('master',type=Path);ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[2]);a=ap.parse_args()
 im=Image.open(a.master).convert('RGBA');assert im.size==(1199,1312)
 # Reviewed bounds preserve complete paper edges, tendrils, trailing wisps,
 # antennae and disconnected effect marks; no neighboring sprite intrusion.
 boxes=[[(61,50,253,274),(296,70,561,270),(649,49,832,274),(890,75,1165,270)],[(30,385,254,565),(285,375,582,563),(625,377,821,568),(883,370,1173,570)],[(52,657,252,904),(305,645,580,880),(638,655,838,901),(891,647,1174,896)],[(32,995,267,1227),(291,1007,573,1226),(617,997,832,1232),(905,999,1166,1234)]]
 result=[]
 for r,species in enumerate(['AWE-010','AWE-013','AWE-028','AWE-037']):
  for c,(side,pose) in enumerate([('front','alert'),('front','action'),('back','alert'),('back','action')]):
   box=boxes[r][c];cut=im.crop(box);assert cut.getbbox()
   path=a.root/f'assets/sprites/action/{species}-{side}-{pose}.png';cut.save(path,optimize=True)
   result.append({'species':species,'side':side,'pose':pose,'source_sha256':sha(a.master),'crop':box,'runtime':'res://'+str(path.relative_to(a.root)),'runtime_sha256':sha(path),'size':list(cut.size),'provenance':'Original first-party AI-assisted GreenKappa Labs field entity action art'})
 (a.root/'data/road-action-art.json').write_text(json.dumps(result,indent=2)+'\n')
if __name__=='__main__':main()
