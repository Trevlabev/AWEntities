"""Verify the *browser loader* descriptor and every part, not merely the pack.

Run from any path with the assembled static site directory:
python production/verify_web_release.py /path/to/assembled/docs
This reconstructs exact bytes and fails for malformed manifest shapes, stale
GODOT_CONFIG sizes, missing files, bad hashes, or out-of-range segments.
Visual/runtime browser qualification is a separate mandatory check.
"""
import json,re,gzip,hashlib,sys
from pathlib import Path
root=Path(sys.argv[1]);html=(root/'index.html').read_text()
loader=re.search(r'<script src="(pack-loader\.[a-f0-9]+\.js)">',html).group(1)
source=(root/loader).read_text()
def extract(name):return json.loads(re.search(r' const '+name+r' = (.*?);\n',source).group(1))
def sha(x):return hashlib.sha256(x).hexdigest()
def collect(parts):
 assert isinstance(parts,list) and parts,"missing part descriptors"
 out=[]
 for part in parts:
  assert isinstance(part,dict) and {'name','size','sha256'}<=part.keys(),"part descriptor must include filename, size and SHA-256"
  assert Path(part['name']).name==part['name'] and isinstance(part['size'],int) and part['size']>0
  b=(root/part['name']).read_bytes()
  assert len(b)==part['size'] and sha(b)==part['sha256'],f"part mismatch: {part['name']}"
  out.append(b)
 return b''.join(out)
d=extract('patch');wasm=extract('wasm');base=collect(d['base']['parts'])
assert len(base)==d['base']['size'] and sha(base)==d['base']['sha256'],"invalid base"
delta=gzip.decompress(collect(d['deltaParts']))
for layer in d.get('extraLayers',[]):
 extra=gzip.decompress(collect(layer['parts']));assert len(extra)==layer['size'];delta+=extra
assert len(delta)==d['literalSize'],"invalid literal size"
segments=[]
for k,off,n in d['segments']:
 assert k in ('base','data') and isinstance(off,int) and isinstance(n,int) and off>=0 and n>0
 b=base if k=='base' else delta;assert off+n<=len(b),"out of range"
 segments.append(b[off:off+n])
pack=b''.join(segments);assert len(pack)==d['size'] and sha(pack)==d['sha256'],"invalid reconstructed pack"
w=collect(wasm['parts']);assert len(w)==wasm['size'] and sha(w)==wasm['sha256'],"invalid wasm"
config=json.loads(re.search(r'const GODOT_CONFIG = (.*?);\n',html).group(1))
assert config['fileSizes']['index.pck']==len(pack),"stale Godot pack size"
assert config['fileSizes']['index.wasm']==len(w),"stale Godot wasm size"
print('PASS exact split-loader reconstruction',loader,len(pack),sha(pack),'wasm',len(w),sha(w))
