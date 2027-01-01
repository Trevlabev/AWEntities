"""Create an exact incremental Godot web-media patch from a verified local equivalent.

Recover the previous public header and directory from a hash-checked literal
layer. Verify every local member and the exact previous byte stream SHA before
reusing any range. Retain immutable public sources; upload only changed members,
new directory/header and alignment padding. No external donor redistributions.
"""
from pathlib import Path
import argparse,bisect,gzip,hashlib,json,struct,sys
from pck_entries import read,verify

def parse_directory(header,directory):
 base,di=struct.unpack_from('<QQ',header,24);at=4;rows={}
 assert struct.unpack_from('<II',header)==(0x43504447,4)
 count=struct.unpack_from('<I',directory)[0]
 for _ in range(count):
  n=struct.unpack_from('<I',directory,at)[0];at+=4;name=directory[at:at+n].rstrip(b'\0').decode();at+=n
  off,size,digest,flags=struct.unpack_from('<QQ16sI',directory,at);at+=36
  assert name not in rows and flags==0 and base+off+size<=di
  rows[name]=(base+off,size,digest)
 assert at==len(directory)
 return base,di,rows

def verify_previous(header,directory,local_path,descriptor):
 base,di,rows=parse_directory(header,directory)
 _,local_base,_,local_entries=read(local_path)
 local={e.path:(local_base+e.offset,e.size,e.digest) for e in local_entries}
 assert set(rows)==set(local)
 hash=hashlib.sha256();hash.update(header);cursor=len(header)
 with local_path.open('rb') as f:
  for name,(start,size,digest) in sorted(rows.items(),key=lambda item:item[1][0]):
   assert start>=cursor and local[name][1:]==(size,digest)
   hash.update(b'\0'*(start-cursor));f.seek(local[name][0]);remain=size;md5=hashlib.md5()
   while remain:
    b=f.read(min(remain,2**20));assert b;hash.update(b);md5.update(b);remain-=len(b)
   assert md5.digest()==digest,name;cursor=start+size
 hash.update(b'\0'*(di-cursor));hash.update(directory)
 assert di+len(directory)==descriptor['size'] and hash.hexdigest()==descriptor['sha256']
 return base,rows,local

def build(args):
 entry=Path(args.prior_header).read_bytes();directory=Path(args.prior_directory).read_bytes()
 old=json.loads(Path(args.prior_manifest).read_text())['pack']
 local_path=Path(args.local_media);base,rows,local=verify_previous(entry,directory,local_path,old)
 changes={};out=Path(args.out);out.mkdir(parents=True,exist_ok=True)
 for arg in args.change:
  logical,file=arg.split('=',1)
  assert logical.startswith('assets/') and not logical.startswith(('assets/private/','assets/production/')) and '..' not in logical
  changes[logical]=Path(file).read_bytes()
 assert changes
 order=sorted(rows,key=lambda k:rows[k][0])+sorted(set(changes)-set(rows))
 # Determine exact new physical offsets and directory without materializing
 # the previous public pack. All unmodified members have identical bytes.
 cursor=base;new_entries={}
 for name in order:
  size=len(changes[name]) if name in changes else rows[name][1]
  md5=hashlib.md5(changes[name]).digest() if name in changes else rows[name][2]
  new_entries[name]=(cursor,size,md5);cursor+=size;cursor+=(-cursor)%16
 new_di=cursor;head=bytearray(entry);struct.pack_into('<Q',head,32,new_di)
 table=bytearray(struct.pack('<I',len(new_entries)))
 for name,(pos,size,digest) in sorted(new_entries.items()):
  n=name.encode();n+=b'\0'*((-len(n))%4)
  table.extend(struct.pack('<I',len(n))+n+struct.pack('<QQ16sI',pos-base,size,digest,0))
 prev_offsets=[0]
 for k,i,n in old['segments']:prev_offsets.append(prev_offsets[-1]+n)
 assert prev_offsets[-1]==old['size']
 segments=[];extra=bytearray();new_hash=hashlib.sha256()
 def emit(k,start,n):
  if n<=0:return
  if segments and segments[-1][0]==k and segments[-1][1]+segments[-1][2]==start:segments[-1][2]+=n
  else:segments.append([k,start,n])
 def literal(f,data):
  if data:
   emit('data',old['literalSize']+len(extra),len(data));extra.extend(data);f.write(data);new_hash.update(data)
 def copy_descriptor(start,n):
  while n:
   i=bisect.bisect_right(prev_offsets,start)-1; assert 0<=i<len(old['segments'])
   k,off,length=old['segments'][i];used=start-prev_offsets[i];take=min(n,length-used)
   emit(k,off+used,take);start+=take;n-=take
 unchanged=0
 with local_path.open('rb') as src,(out/'game-media.pck').open('wb') as f:
  literal(f,head)
  assert f.tell()==base
  for name in order:
   pos,n,digest=new_entries[name];assert f.tell()==pos
   if name in changes:literal(f,changes[name])
   else:
    copy_descriptor(rows[name][0],n);src.seek(local[name][0]);remain=n
    while remain:
     b=src.read(min(2**20,remain));assert b;f.write(b);new_hash.update(b);remain-=len(b)
    unchanged+=1
   literal(f,b'\0'*((-f.tell())%16))
  assert f.tell()==new_di;literal(f,table)
 # Full logical integrity is checked on the actual locally written output;
 # old virtual copy ranges correspond to the fully verified previous stream.
 output=out/'game-media.pck';actual=verify(output)
 assert actual=={k:v[2].hex() for k,v in new_entries.items()}
 compressed=gzip.compress(extra,compresslevel=6,mtime=0);prefix=hashlib.sha256(compressed).hexdigest()[:12];parts=[]
 for i in range(0,len(compressed),300000):
  b=compressed[i:i+300000];name=f'index.extra.{prefix}.part{i//300000}';(out/name).write_bytes(b)
  parts.append({'name':name,'size':len(b),'sha256':hashlib.sha256(b).hexdigest()})
 patch=dict(old,size=output.stat().st_size,sha256=new_hash.hexdigest(),literalSize=old['literalSize']+len(extra),segments=segments)
 patch['extraLayers']=[*old.get('extraLayers',[]),{'size':len(extra),'parts':parts}]
 assert sum(x[2] for x in segments)==patch['size']
 (out/'patch.json').write_text(json.dumps(patch,indent=2))
 evidence={'prior_verified_sha256':old['sha256'],'new_media_sha256':patch['sha256'],'bytes':patch['size'],'unchanged_members':unchanged,'changed_members':sorted(changes),'members':len(new_entries),'new_literal_bytes':len(extra),'compressed_delta_bytes':len(compressed),'new_parts':len(parts),'all_members_verified':True}
 (out/'evidence.json').write_text(json.dumps(evidence,indent=2));print(json.dumps(evidence))

if __name__=='__main__':
 p=argparse.ArgumentParser()
 p.add_argument('--prior-header',required=True);p.add_argument('--prior-directory',required=True);p.add_argument('--prior-manifest',required=True);p.add_argument('--local-media',required=True);p.add_argument('--out',required=True);p.add_argument('--change',action='append',required=True)
 build(p.parse_args())
