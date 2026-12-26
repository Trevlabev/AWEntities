"""Import founder-provided, hash-verified private content without writing source."""
import argparse,hashlib,json,zipfile
from pathlib import Path,PurePosixPath
ap=argparse.ArgumentParser();ap.add_argument('source_zip',type=Path);ap.add_argument('--project',type=Path,default=Path(__file__).resolve().parents[1]);args=ap.parse_args()
root=args.project.resolve()
with zipfile.ZipFile(args.source_zip) as z:
 manifest=json.loads(z.read('SHA256-MANIFEST.json'));seen=set();payload=[]
 for item in manifest:
  name=item['path'];p=PurePosixPath(name)
  if p.is_absolute() or '..' in p.parts or len(p.parts)<2 or p.parts[0]!='AWEntities-Godot':raise ValueError('Invalid member '+name)
  if name in seen:raise ValueError('Duplicate member '+name)
  seen.add(name)
  rel=PurePosixPath(*p.parts[1:]);b=z.read(name)
  if hashlib.sha256(b).hexdigest()!=item['sha256'] or len(b)!=item['bytes']:raise ValueError('Invalid hash '+name)
  if rel.parts[0] in ('assets','data') or (rel.parts[0]=='scenes' and (rel.name.startswith('Map_') or rel.name=='Terrain.tres')):
   out=(root/str(rel)).resolve()
   if not out.is_relative_to(root):raise ValueError('Unsafe destination')
   if out.exists() and out.read_bytes()!=b:raise ValueError('Conflicting content: '+str(rel))
   payload.append((out,b))
 for out,b in payload:out.parent.mkdir(parents=True,exist_ok=True);out.write_bytes(b)
print('Imported',len(payload),'verified private content items. Run Godot import locally.')
