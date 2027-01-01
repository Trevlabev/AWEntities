"""No path deletion. Compact unencrypted Godot 4.8 PCK v4 only; exact duplicate payloads share an offset.
Fail closed on unsupported metadata. Historical source and original pack untouched."""
from pathlib import Path
import argparse,struct,hashlib,json,os,shutil
from audit_pack import inspect,digest_file
p=argparse.ArgumentParser();p.add_argument('original');p.add_argument('inventory');p.add_argument('output');p.add_argument('proof');a=p.parse_args()
orig=Path(a.original);out=Path(a.output);assert orig.resolve()!=out.resolve() and not out.exists()
meta,rows=inspect(orig,True);audit=json.load(open(a.inventory));assert meta==audit['meta'];assert rows==audit['inventory'];dups=audit['duplicate_groups'];alias={};actual_groups=[]
with orig.open('rb') as f:
 for d in dups:
  unique=sorted(d['members'],key=lambda x:x['offset']); first=unique[0]
  # byte identity independent of hashes - these are small files, compare actual bytes once.
  f.seek(first['offset']);b=f.read(first['size']);assert hashlib.sha256(b).hexdigest()==d['sha256']
  for member in unique[1:]:
   f.seek(member['offset']);assert f.read(member['size'])==b
   alias[member['path']]=first['path']
  actual_groups.append(dict(canonical=first['path'],aliases=[x['path'] for x in unique[1:]],bytes=d['size']))
new_offsets={};base=meta['base'];tmp=out.with_suffix('.partial')
try:
 with orig.open('rb') as f,tmp.open('xb') as g:
  header=bytearray(f.read(base));g.write(header)
  for row in sorted(rows,key=lambda x:x['offset']):
   path=row['path']
   if path in alias:new_offsets[path]=new_offsets[alias[path]];continue
   assert (g.tell()-base)%16==0
   new_offsets[path]=g.tell()-base
   f.seek(row['offset']);n=row['size']
   while n:
    data=f.read(min(n,2**20));assert data;g.write(data);n-=len(data)
   g.write(b'\0'*((-g.tell()+base)%16))
  dirpos=g.tell();f.seek(meta['dirpos']);g.write(f.read(4))
  for row in rows:
   n_raw=f.read(4);n=struct.unpack('<I',n_raw)[0];path=f.read(n);off_size=f.read(16);md5=f.read(16);flags=f.read(4)
   assert path.rstrip(b'\0').decode()==row['path'] and n==row['name_size'] and struct.unpack('<2Q',off_size)==(row['offset']-base,row['size']) and md5.hex()==row['md5'] and flags==b'\0'*4
   g.write(n_raw);g.write(path);g.write(struct.pack('<2Q',new_offsets[row['path']],row['size']));g.write(md5);g.write(flags)
  # Preserve original directory/footer padding precisely.
  shutil.copyfileobj(f,g,1024*1024)
  g.seek(32);g.write(struct.pack('<Q',dirpos))
  g.flush();os.fsync(g.fileno())
 new_meta,new_rows=inspect(tmp,True);assert new_meta['count']==meta['count'] and len(rows)==len(new_rows)
 # Independent compare each old path's actual bytes and new offset bytes, not only PCK MD5 directory.
 with orig.open('rb') as f,tmp.open('rb') as g:
  for old,new in zip(rows,new_rows):
   assert (old['path'],old['size'],old['md5'])==(new['path'],new['size'],new['md5'])
   assert digest_file(f,old['offset'],old['size'])==digest_file(g,new['offset'],new['size']),old['path']
 tmp.rename(out)
 proof={'original_pack_sha256':hashlib.file_digest(orig.open('rb'),'sha256').hexdigest(),'candidate_pack_sha256':hashlib.file_digest(out.open('rb'),'sha256').hexdigest(),'original_bytes':meta['bytes'],'candidate_bytes':out.stat().st_size,'saved_bytes':meta['bytes']-out.stat().st_size,'unchanged_paths':len(rows),'path_payload_sha256_parity':True,'dedup_groups':actual_groups,'disclaimer':'No logical asset removed; raw duplicate bytes compacted. No frame-rate claim; native parity required before adoption.'}
 Path(a.proof).write_text(json.dumps(proof,indent=2)+'\n');print(json.dumps({k:v for k,v in proof.items() if k!='dedup_groups'},indent=2))
except Exception:
 if tmp.exists():tmp.unlink()
 raise
