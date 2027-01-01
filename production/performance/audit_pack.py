from pathlib import Path
import argparse,struct,hashlib,json,collections,os

def digest_file(f,pos,n,alg='sha256'):
 f.seek(pos); h=hashlib.new(alg)
 while n:
  b=f.read(min(n,2**20)); assert b;h.update(b);n-=len(b)
 return h.hexdigest()
def inspect(path,qualify=False):
 path=Path(path); rows=[]
 with path.open('rb') as f:
  b=f.read(40);magic,fmt,major,minor,patch,flags,base,dirpos=struct.unpack('<6I2Q',b)
  assert (magic,fmt,major,minor,flags)==(0x43504447,4,4,8,2)
  f.seek(dirpos);count=struct.unpack('<I',f.read(4))[0]
  for _ in range(count):
   n=struct.unpack('<I',f.read(4))[0];assert 0<n<4096
   raw=f.read(n);name=raw.rstrip(b'\0').decode();off,size=struct.unpack('<2Q',f.read(16));md5=f.read(16).hex();flags=struct.unpack('<I',f.read(4))[0]
   assert flags==0 and off+base+size<=dirpos
   rows.append(dict(path=name,offset=base+off,size=size,md5=md5,name_size=n))
  if qualify:
   for r in rows: assert digest_file(f,r['offset'],r['size'],'md5')==r['md5'],r['path']
 return dict(base=base,dirpos=dirpos,format=fmt,major=major,minor=minor,patch=patch,count=count,bytes=path.stat().st_size),rows

def audit(path,output):
 meta,rows=inspect(path,True); buckets=collections.defaultdict(list);dups=collections.defaultdict(list)
 for r in rows:
  x=r['path'];group=x.split('/')[0] if not x.startswith('.godot/imported/') else 'imported '+x.rsplit('.',1)[-1]
  buckets[group].append(r);dups[(r['size'],r['md5'])].append(r)
 duplicates=[]
 with open(path,'rb') as f:
  for (size,md5),d in dups.items():
   if len(d)<2 or size==0:continue
   # cryptographic verification of actual byte identity: stronger than MD5 index and independent of path.
   hashes=collections.defaultdict(list)
   for r in d:hashes[digest_file(f,r['offset'],size)].append(r)
   for sha,items in hashes.items():
    if len(items)>1:duplicates.append(dict(size=size,sha256=sha,duplicate_bytes=size*(len(set(x['offset'] for x in items))-1),members=items))
 duplicates.sort(key=lambda x:x['duplicate_bytes'],reverse=True)
 result=dict(meta=meta,buckets={k:dict(count=len(v),bytes=sum(r['size'] for r in v)) for k,v in sorted(buckets.items(),key=lambda x:-sum(r['size'] for r in x[1]))},duplicate_groups=duplicates,recoverable_duplicate_payload_bytes=sum(d['duplicate_bytes'] for d in duplicates),largest=sorted(rows,key=lambda r:-r['size'])[:75],inventory=rows)
 Path(output).write_text(json.dumps(result,indent=2)+'\n')
 print(json.dumps({'meta':meta,'buckets':result['buckets'],'duplicate_groups':len(duplicates),'duplicate_bytes':result['recoverable_duplicate_payload_bytes'],'largest_duplicates':[dict(bytes=d['duplicate_bytes'],members=[x['path'] for x in d['members']]) for d in duplicates[:12]],'largest':result['largest'][:10]},indent=2))
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('pack');p.add_argument('output');a=p.parse_args();audit(a.pack,a.output)
