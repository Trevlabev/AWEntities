"""Exact path-preserving split of a qualified Godot 4.8 pack into title resources and deferred media.
Prototype production qualification tool; never edits/mutates canonical state or original pack.
"""
from pathlib import Path
import sys,struct,hashlib,re,json,collections
from pck_entries import read,verify
src=Path(sys.argv[1]);root=Path(sys.argv[2]);root.mkdir(parents=True,exist_ok=True)
header,base,di,rows=read(src)
by_path={e.path:e for e in rows};imports={}
with src.open('rb') as f:
 for e in rows:
  if not e.path.endswith('.import'):continue
  f.seek(base+e.offset);s=f.read(e.size).decode(errors='ignore')
  paths=[p for p in re.findall(r'res://([^"\r\n]+)',s) if p in by_path and p!=e.path]
  imports[e.path]=paths
# Conservative title set: all UI media, title and any shared menu/click audio, splash. All gameplay
# code, data, scenes, engine configs and font files stay core; resource references and payload
# move together. This first-stage split blocks field entry until entire deferred pack mounts.
def title_asset(path):
 return path.startswith('assets/ui/') or path.startswith('assets/title.') or path.startswith('assets/music/title.') or path.startswith('assets/sfx/ui') or path.startswith('assets/sfx/menu')
payload_refs={p for paths in imports.values() for p in paths}
keep=set()
for e in rows:
 if e.path.endswith('.import'):
  if title_asset(e.path) or not imports[e.path]:keep.add(e.path);keep.update(imports[e.path])
 elif e.path in payload_refs:continue
 elif e.path.startswith('assets/') and e.path.lower().endswith(('.png','.webp','.svg','.ogg','.wav','.ogv','.jpg','.jpeg','.mp3')) and not title_asset(e.path):continue
 else:keep.add(e.path)
# dependency: a shared import payload remains in core if any core logical source needs it.
for name,paths in imports.items():
 if name in keep:keep.update(paths)
defer={e.path for e in rows}-keep
assert keep.isdisjoint(defer) and len(keep)+len(defer)==len(rows)
def write_pack(path,names):
 entries=[]
 with src.open('rb') as a,path.open('wb') as f:
  a.seek(0);f.write(a.read(base))
  for e in sorted((by_path[k] for k in names),key=lambda e:e.offset):
   a.seek(base+e.offset);data=a.read(e.size);assert hashlib.md5(data).digest()==e.digest
   off=f.tell()-base;assert off%16==0
   f.write(data);f.write(b'\0'*((-f.tell())%16));entries.append((e,off))
  newdi=f.tell();f.write(struct.pack('<I',len(entries)))
  for e,off in sorted(entries,key=lambda x:x[0].path):
   f.write(struct.pack('<I',len(e.name))+e.name+struct.pack('<QQ',off,e.size)+e.digest+struct.pack('<I',e.flags))
  f.seek(32);f.write(struct.pack('<Q',newdi))
 return {'path':path.name,'entries':len(entries),'bytes':path.stat().st_size,'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
core=write_pack(root/'title-core.pck',keep);tail=write_pack(root/'game-media.pck',defer)
a=verify(root/'title-core.pck');b=verify(root/'game-media.pck');orig={e.path:e.digest.hex() for e in rows};assert not (a.keys()&b.keys()) and (a|b)==orig
manifest={'original_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'title':core,'deferred':tail,'all_paths_byte_exact':True,'title_paths':sorted(keep),'deferred_paths':sorted(defer)}
(root/'split-manifest.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps({'title':core,'deferred':tail,'original':src.stat().st_size,'verified_paths':len(orig)}))
