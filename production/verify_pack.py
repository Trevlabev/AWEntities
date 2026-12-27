import hashlib,struct,sys,json,os
from pathlib import Path
def inspect(path):
 with open(path,'rb') as f:
  b=f.read(40); magic,version,major,minor,patch,flags,base,diroff=struct.unpack('<6I2Q',b)
  assert magic==0x43504447 and version==4 and (major,minor)==(4,8) and flags==2
  f.seek(diroff);count=struct.unpack('<I',f.read(4))[0];rows={}
  for _ in range(count):
   n=struct.unpack('<I',f.read(4))[0];assert 0<n<4096
   name=f.read(n).rstrip(b'\0').decode('utf-8');off,size=struct.unpack('<2Q',f.read(16));digest=f.read(16);flags=struct.unpack('<I',f.read(4))[0];assert flags==0 and name not in rows and off+base+size<=diroff
   rows[name]=(off+base,size,digest.hex())
  for name,(pos,size,digest) in rows.items():
   f.seek(pos);data=f.read(size);assert hashlib.md5(data).hexdigest()==digest,(name,size,digest)
   assert not name.startswith(('tests/','production/','masters/','evidence/','directives/')) and not name.lower().endswith(('.gba','.nds','.rom','.zip','.blend')),name
   if name.lower().endswith('.wav'):assert name.startswith('assets/sfx/') or name.startswith('.godot/imported/') and 'wav-' in name,name
 return rows
if len(sys.argv)!=5:
 raise SystemExit("Usage: verify_pack.py WEB_PCK WINDOWS_PCK BASELINE_PCK OUTPUT_MANIFEST")
a=inspect(sys.argv[1]);b=inspect(sys.argv[2]);old=inspect(sys.argv[3])
print('Web checks',len(a),'Windows checks',len(b),'old baseline',len(old))
assert set(a)==set(b)
print('new paths',len(set(a)-set(old)),'removed paths',len(set(old)-set(a)))
Path(sys.argv[4]).write_text(json.dumps({'web':a,'windows':b},indent=2))
print('all members checked, no private inputs, matching web/windows path inventory')
