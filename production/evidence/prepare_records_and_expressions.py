"""Original authored evidence and dialogue assets derived from privately archived masters."""
from pathlib import Path
from PIL import Image,ImageOps
import hashlib,json,argparse
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser();ap.add_argument('items',type=Path);ap.add_argument('portraits',type=Path);ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parents[2]);a=ap.parse_args()
 root=a.root;items=Image.open(a.items).convert('RGBA');faces=Image.open(a.portraits).convert('RGB')
 # Visually inspected grouped components; include disconnected accessories
 # without clipping the neighboring contact-sheet cells.
 entries=[];names=['supply-salve','supply-cell','supply-buffer','record-punchcards','record-mail','record-telephone','record-testimony','record-register','record-signal']
 boxes=[(36,43,474,333),(619,5,834,334),(974,28,1418,338),(27,373,477,695),(519,360,919,684),(949,382,1433,696),(37,713,433,1078),(469,738,946,1074),(1005,707,1411,1082)]
 assert items.size==(1448,1086),items.size
 for name,box in zip(names,boxes):
  im=items.crop(box);im.thumbnail((320,320),Image.Resampling.LANCZOS)
  final=Image.new('RGBA',(340,340));final.alpha_composite(im,((340-im.width)//2,(340-im.height)//2))
  path=root/f'assets/ui/evidence/{name}.png';final.save(path,optimize=True)
  entries.append({'key':name,'runtime':'res://'+str(path.relative_to(root)),'master_sha256':sha(a.items),'crop':box,'sha256':sha(path),'size':[340,340]})
 w,h=faces.size
 for row,role in enumerate(['rhea','mara','june']):
  for col,mood in enumerate(['concern','relieved','focused']):
   # Keep existing face identity, crop each independent artwork cell.
   box=(round(col*w/3)+1,round(row*h/3)+1,round((col+1)*w/3)-1,round((row+1)*h/3)-1)
   im=ImageOps.fit(faces.crop(box),(400,400),Image.Resampling.LANCZOS)
   path=root/f'assets/cinematic/portraits/expressions/{role}-{mood}.webp';im.save(path,'WEBP',quality=92)
   entries.append({'key':role+'-'+mood,'runtime':'res://'+str(path.relative_to(root)),'master_sha256':sha(a.portraits),'crop':box,'sha256':sha(path),'size':[400,400]})
 (root/'data/evidence-expression-art.json').write_text(json.dumps(entries,indent=2)+'\n')
if __name__=='__main__':main()
