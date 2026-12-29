"""Extend an existing direct immutable base/literal loader with separate verified literal layers.
No previous pack needs to be loaded recursively. Unchanged entries reuse their direct base/data ranges.
"""
from pathlib import Path
import hashlib,struct,re,json,bisect,gzip,sys
docs=Path(sys.argv[1]);new_path=Path(sys.argv[2]);version=sys.argv[3]
def sha(b):return hashlib.sha256(b).hexdigest()
html=(docs/'index.html').read_text()
prior_name=re.search(r'<script src="(pack-loader\.[a-f0-9]+\.js)">',html).group(1)
loader=(docs/prior_name).read_text()
def read(name):return json.loads(re.search(r' const '+name+r' = (.*?);\n',loader).group(1))
old=read('patch');wasm=read('wasm')
def parts(desc):
 result=[]
 for p in desc:
  raw=(docs/p['name']).read_bytes();assert len(raw)==p['size'] and sha(raw)==p['sha256']
  result.append(raw)
 return b''.join(result)
base=parts(old['base']['parts']);assert sha(base)==old['base']['sha256']
old_literal=gzip.decompress(parts(old['deltaParts']))
for layer in old.get('extraLayers',[]):
 b=gzip.decompress(parts(layer['parts']));assert len(b)==layer['size'];old_literal+=b
assert len(old_literal)==old['literalSize']
streams={'base':base,'data':old_literal}
prior=b''.join(streams[k][i:i+n] for k,i,n in old['segments']);assert sha(prior)==old['sha256']
new=new_path.read_bytes()
def inspect(buf):
 magic,ver,major,minor,patch,flags,base_off,diroff=struct.unpack_from('<6I2Q',buf)
 assert (magic,ver,major,minor,flags)==(0x43504447,4,4,8,2)
 count=struct.unpack_from('<I',buf,diroff)[0];at=diroff+4;rows={}
 for _ in range(count):
  n=struct.unpack_from('<I',buf,at)[0];at+=4;assert 0<n<4096
  name=buf[at:at+n].rstrip(b'\0').decode();at+=n
  off,size=struct.unpack_from('<2Q',buf,at);at+=16
  digest=buf[at:at+16].hex();at+=16
  fl=struct.unpack_from('<I',buf,at)[0];at+=4
  assert fl==0 and name not in rows and off+base_off+size<=diroff
  pos=off+base_off
  assert hashlib.md5(buf[pos:pos+size]).hexdigest()==digest
  assert not name.startswith(('tests/','production/','masters/','evidence/','directives/')) and not name.lower().endswith(('.gba','.nds','.rom','.zip','.blend')),name
  rows[name]=(pos,size,digest)
 return rows
old_rows=inspect(prior);new_rows=inspect(new)
prev_offsets=[0]
for k,i,n in old['segments']:prev_offsets.append(prev_offsets[-1]+n)
segments=[];extra=bytearray();cursor=0;unchanged=0
def emit(k,start,n):
 if n<=0:return
 if segments and segments[-1][0]==k and segments[-1][1]+segments[-1][2]==start:segments[-1][2]+=n
 else:segments.append([k,start,n])
def literal(a,b):
 if b<=a:return
 emit('data',len(old_literal)+len(extra),b-a);extra.extend(new[a:b])
def copy(a,n):
 while n:
  i=bisect.bisect_right(prev_offsets,a)-1
  k,off,length=old['segments'][i];shift=a-prev_offsets[i];count=min(n,length-shift)
  emit(k,off+shift,count);a+=count;n-=count
for name,(pos,n,d) in sorted(new_rows.items(),key=lambda x:x[1][0]):
 if pos<cursor:raise RuntimeError(name)
 literal(cursor,pos)
 if name in old_rows and old_rows[name][1:]==(n,d):
  copy(old_rows[name][0],n);unchanged+=1
 else:literal(pos,pos+n)
 cursor=pos+n
literal(cursor,len(new))
combined=old_literal+extra
assert b''.join((base if k=='base' else combined)[a:a+n] for k,a,n in segments)==new
compressed=gzip.compress(extra,compresslevel=9,mtime=0);digest=sha(compressed);extra_parts=[]
# Each blob remains small enough for reliable connector publication.
for i in range(0,len(compressed),600000):
 b=compressed[i:i+600000];name=f'index.extra.{digest[:12]}.part{i//600000}'
 (docs/name).write_bytes(b);extra_parts.append({'name':name,'size':len(b),'sha256':sha(b)})
patch=dict(old,size=len(new),sha256=sha(new),literalSize=len(old_literal)+len(extra),segments=segments)
patch['extraLayers']=old.get('extraLayers',[])+[{'size':len(extra),'parts':extra_parts}]
loader=re.sub(r' const patch = .*?;\n',' const patch = '+json.dumps(patch,separators=(',',':'))+';\n',loader,count=1)
if 'for(const layer of patch.extraLayers' not in loader:
 loader=loader.replace('const literal=new Uint8Array(await new Response', 'let literal=new Uint8Array(await new Response')
 loader=loader.replace('  if(literal.length!==patch.literalSize)', '''  for(const layer of patch.extraLayers||[]){
   const packed=await Promise.all(layer.parts.map(checked));
   const addition=new Uint8Array(await new Response(new Blob(packed).stream().pipeThrough(new DecompressionStream("gzip"))).arrayBuffer());
   if(addition.length!==layer.size)throw Error("Game extension length mismatch");
   const joined=new Uint8Array(literal.length+addition.length);
   joined.set(literal);joined.set(addition,literal.length);literal=joined;
  }
  if(literal.length!==patch.literalSize)''')
name='pack-loader.'+sha(loader.encode())[:12]+'.js';(docs/name).write_text(loader)
html=html.replace(prior_name,name)
config=json.loads(re.search(r'const GODOT_CONFIG = (.*?);\n',html).group(1));config['fileSizes']['index.pck']=len(new)
html=re.sub(r'const GODOT_CONFIG = .*?;\n','const GODOT_CONFIG = '+json.dumps(config,separators=(',',':'))+';\n',html,count=1)
(docs/'index.html').write_text(html)
(docs/'parts-manifest.json').write_text(json.dumps({'version':version,'pack':patch,'wasm':wasm},indent=2)+'\n')
# Preserve the release's authored README; generate only when absent.
if not (docs/'README.md').exists():
 (docs/'README.md').write_text('# AWEntities: IRREGULAR — '+version+'\n\nVerified immutable game files. Existing saves are preserved.\n')
files={'.nojekyll','README.md','index.html','index.js','index.audio.position.worklet.js','index.audio.worklet.js','parts-manifest.json',name}
# Keep the exactly referenced versioned Godot JS transport adapter, when active.
files.update(re.findall(r'<script src="(engine-loader\.[a-f0-9]+\.js)">',html))
files.update(p['name'] for p in patch['base']['parts']+patch['deltaParts']+wasm['parts'])
for l in patch['extraLayers']:files.update(p['name'] for p in l['parts'])
(docs/'pages-sha256.json').write_text(json.dumps({n:sha((docs/n).read_bytes()) for n in sorted(files)},indent=2)+'\n')
print('PCK',len(new),sha(new),'files',len(new_rows),'unchanged',unchanged,'new-literal',len(extra),'compressed',len(compressed),'extra parts',len(extra_parts),'pages',len(files)+1)

