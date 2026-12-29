import struct,hashlib,math,pathlib,sys,json
from dataclasses import dataclass
@dataclass
class Entry:
 path:str; name:bytes; offset:int; size:int; digest:bytes; flags:int

def read(path):
 path=pathlib.Path(path)
 with path.open('rb') as f:
  h=f.read(112);assert h[:4]==b'GDPC' and struct.unpack_from('<I',h,4)[0]==4
  base,di=struct.unpack_from('<QQ',h,24);f.seek(di);n,=struct.unpack('<I',f.read(4));rows=[]
  for _ in range(n):
   sz,=struct.unpack('<I',f.read(4));name=f.read(sz);off,size=struct.unpack('<QQ',f.read(16));md=f.read(16);flags,=struct.unpack('<I',f.read(4));rows.append(Entry(name.rstrip(b'\0').decode(),name,off,size,md,flags))
  return h,base,di,rows

def get(path,key):
 h,b,d,rows=read(path);e=[x for x in rows if x.path==key or x.path=='res://'+key];assert len(e)==1,(key,e);e=e[0]
 with open(path,'rb') as f:f.seek(b+e.offset);s=f.read(e.size)
 assert hashlib.md5(s).digest()==e.digest;return s

def verify(path):
 _,b,d,rows=read(path)
 with open(path,'rb') as f:
  for x in rows:
   if x.flags!=0:raise Exception('flags',x.path,x.flags)
   f.seek(b+x.offset);s=f.read(x.size);assert hashlib.md5(s).digest()==x.digest,(x.path,x.offset,x.size)
 print('verified',len(rows),'members')
 return {x.path:x.digest.hex() for x in rows}

def patch(src,out,replacements):
 h,base,di,rows=read(src);out=pathlib.Path(out);src=pathlib.Path(src);rep={}
 for key,data in replacements.items():
  match=[x for x in rows if x.path==key];assert len(match)==1,key;rep[key]=(match[0],data)
 with src.open('rb') as a,out.open('wb') as f:
  a.seek(0);remaining=di
  while remaining:
   v=a.read(min(remaining,8*1024*1024));assert v;f.write(v);remaining-=len(v)
  for key,(e,data) in rep.items():
   pad=(-f.tell())%16;f.write(b'\0'*pad);e.offset=f.tell()-base;e.size=len(data);e.digest=hashlib.md5(data).digest();f.write(data)
  pad=(-f.tell())%16;f.write(b'\0'*pad);newdi=f.tell();f.write(struct.pack('<I',len(rows)))
  for e in rows:f.write(struct.pack('<I',len(e.name))+e.name+struct.pack('<QQ',e.offset,e.size)+e.digest+struct.pack('<I',e.flags))
  f.seek(32);f.write(struct.pack('<Q',newdi))
 return verify(out)
