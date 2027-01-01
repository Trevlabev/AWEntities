"""Rewrite a Godot 4.8 PCK's logical members once, replacing only specified
payloads. Unlike an append-only edit this discards only unreachable old bytes;
every existing logical path remains present and MD5-verified. No upload."""
import argparse,struct,hashlib
from pathlib import Path
from pck_entries import read,verify
def build(source,out,changes):
 header,base,_,rows=read(source)
 original={e.path:e for e in rows}
 content=dict(changes)
 # Replace plain raw GDScript when present instead of leaving superseded remap.
 # Only explicit script changes authorize this change to logical entries.
 for path in content:
  assert '..' not in path and not path.startswith('/')
  if path.endswith('.gd'):original.pop(path+'.remap',None)
 names=sorted(original,key=lambda n:original[n].offset)+sorted(set(content)-set(original))
 entries={}
 with source.open('rb') as src,out.open('w+b') as f:
  src.seek(0);f.write(src.read(base))
  for name in names:
   off=f.tell()-base;assert off%16==0
   if name in content:
    b=content[name];f.write(b);digest=hashlib.md5(b).digest();size=len(b);flags=0
   else:
    e=original[name];size=e.size;flags=e.flags;src.seek(base+e.offset);remaining=size;md5=hashlib.md5()
    while remaining:
     b=src.read(min(remaining,2**20));assert b;f.write(b);md5.update(b);remaining-=len(b)
    digest=md5.digest();assert digest==e.digest,name
   entries[name]=(off,size,digest,flags)
   f.write(b'\0'*((-f.tell())%16))
  di=f.tell();f.write(struct.pack('<I',len(entries)))
  for n,e in sorted(entries.items()):
   b=n.encode();b+=b'\0'*((-len(b))%4)
   f.write(struct.pack('<I',len(b))+b+struct.pack('<QQ16sI',*e))
  f.seek(32);f.write(struct.pack('<Q',di))
 actual=verify(out);assert actual=={k:v[2].hex() for k,v in entries.items()}
 with out.open('rb') as f:print(out.name,len(actual),out.stat().st_size,hashlib.file_digest(f,'sha256').hexdigest())
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('input',type=Path);p.add_argument('output',type=Path);p.add_argument('--change',action='append',default=[]);p.add_argument('--version-from');p.add_argument('--version-to');a=p.parse_args()
 changes={n:Path(f).read_bytes() for n,f in (x.split('=',1) for x in a.change)}
 if bool(a.version_from)!=bool(a.version_to):p.error('Provide both version strings')
 if a.version_from:
  _,base,_,rows=read(a.input);e=next(e for e in rows if e.path=='project.binary')
  with a.input.open('rb') as f:f.seek(base+e.offset);b=f.read(e.size)
  old=a.version_from.encode();new=a.version_to.encode();assert len(old)==len(new) and b.count(old)==1 and hashlib.md5(b).digest()==e.digest
  changes['project.binary']=b.replace(old,new)
 build(a.input,a.output,changes)
