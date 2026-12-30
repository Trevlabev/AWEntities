"""Rebuild the deployed progressive title/media descriptor without replacing the
versioned engine or its graphics recovery shell. Existing immutable chunks remain
available for rollback. Arguments: baseline docs, freshly split packs, output docs,
full native pack, version."""
from pathlib import Path
import bisect,gzip,hashlib,json,re,shutil,struct,sys
source,split,out,native=map(Path,sys.argv[1:5]);version=sys.argv[5]
out.mkdir(parents=True,exist_ok=True)
sha=lambda b:hashlib.sha256(b).hexdigest()
for p in source.iterdir():
 if p.is_file() and not out.joinpath(p.name).exists():out.joinpath(p.name).hardlink_to(p.resolve())
def write(name,b):
 p=out/name;tmp=p.with_suffix(p.suffix+".tmp");tmp.write_bytes(b);tmp.replace(p)
def read(n):return (source/n).read_bytes()
html=read("play.html").decode()
prior_name=re.search(r'<script src="(pack-loader\.[a-f0-9]+\.js)">',html)[1]
loader=read(prior_name).decode()
def extract(k):return json.loads(re.search(r' const '+k+r' = (.*?);\n',loader)[1])
old=extract('patch');wasm=extract('wasm');title_old=extract('title')
def parts(desc):
 result=[]
 for p in desc:
  b=read(p['name']);assert len(b)==p['size'] and sha(b)==p['sha256'];result.append(b)
 return b''.join(result)
base=parts(old['base']['parts']);assert sha(base)==old['base']['sha256']
literal=gzip.decompress(parts(old['deltaParts']))
for layer in old.get('extraLayers',[]):
 b=gzip.decompress(parts(layer['parts']));assert len(b)==layer['size'];literal+=b
assert len(literal)==old['literalSize']
streams={'base':base,'data':literal}
prior=b''.join(streams[k][i:i+n] for k,i,n in old['segments'])
assert sha(prior)==old['sha256']
previous_title=parts(title_old['parts']);assert sha(previous_title)==title_old['sha256']
def inspect(b):
 magic,ver,major,minor,patch,flags,base_off,diroff=struct.unpack_from('<6I2Q',b)
 assert (magic,ver,major,minor,flags)==(0x43504447,4,4,8,2)
 count=struct.unpack_from('<I',b,diroff)[0];at=diroff+4;rows={}
 for _ in range(count):
  n=struct.unpack_from('<I',b,at)[0];at+=4;assert 0<n<4096
  name=b[at:at+n].rstrip(b'\0').decode();at+=n
  off,size=struct.unpack_from('<2Q',b,at);at+=16
  digest=b[at:at+16].hex();at+=16
  fl=struct.unpack_from('<I',b,at)[0];at+=4
  assert fl==0 and name not in rows and off+base_off+size<=diroff
  pos=off+base_off
  assert hashlib.md5(b[pos:pos+size]).hexdigest()==digest
  assert not name.startswith(('tests/','production/','masters/','evidence/','directives/')) and not name.lower().endswith(('.gba','.nds','.rom','.zip','.blend')),name
  rows[name]=(pos,size,digest)
 return rows
new=(split/'game-media.pck').read_bytes();title_data=(split/'title-core.pck').read_bytes()
old_rows=inspect(prior);new_rows=inspect(new);old_title_rows=inspect(previous_title);new_title_rows=inspect(title_data)
missing=set(old_rows)|set(old_title_rows);missing-=set(new_rows)|set(new_title_rows)
assert not missing,sorted(missing)
prev_offsets=[0]
for k,i,n in old['segments']:prev_offsets.append(prev_offsets[-1]+n)
segments=[];extra=bytearray();cursor=0;unchanged=0
def emit(k,start,n):
 if n<=0:return
 if segments and segments[-1][0]==k and segments[-1][1]+segments[-1][2]==start:segments[-1][2]+=n
 else:segments.append([k,start,n])
def lit(a,b):
 if b>a:emit('data',len(literal)+len(extra),b-a);extra.extend(new[a:b])
def copy(a,n):
 while n:
  i=bisect.bisect_right(prev_offsets,a)-1
  k,off,length=old['segments'][i];shift=a-prev_offsets[i];cnt=min(n,length-shift)
  emit(k,off+shift,cnt);a+=cnt;n-=cnt
for name,(pos,n,d) in sorted(new_rows.items(),key=lambda x:x[1][0]):
 assert pos>=cursor,name
 lit(cursor,pos)
 if name in old_rows and old_rows[name][1:]==(n,d):copy(old_rows[name][0],n);unchanged+=1
 else:lit(pos,pos+n)
 cursor=pos+n
lit(cursor,len(new))
combined=literal+extra
assert b''.join((base if k=='base' else combined)[a:a+n] for k,a,n in segments)==new
changed=[]
def chunk(blob,prefix):
 digest=sha(blob);result=[]
 for i in range(0,len(blob),600000):
  b=blob[i:i+600000];name=f'{prefix}.{digest[:12]}.part{i//600000}';write(name,b);changed.append(name);result.append({'name':name,'size':len(b),'sha256':sha(b)})
 return result
compressed=gzip.compress(extra,compresslevel=9,mtime=0)
extra_parts=chunk(compressed,"index.extra")
patch=dict(old,size=len(new),sha256=sha(new),literalSize=len(literal)+len(extra),segments=segments)
patch['extraLayers']=old.get('extraLayers',[])+[{'size':len(extra),'parts':extra_parts}]
title={'size':len(title_data),'sha256':sha(title_data),'parts':chunk(title_data,"title-core")}
for k,v in [('patch',patch),('title',title)]:
 loader=re.sub(r' const '+k+r' = .*?;\n',' const '+k+' = '+json.dumps(v,separators=(',',':'))+';\n',loader,count=1)
name='pack-loader.'+sha(loader.encode())[:12]+'.js';write(name,loader.encode());changed.append(name)
html=html.replace(prior_name,name)
config=json.loads(re.search(r'const GODOT_CONFIG = (.*?);\n',html)[1]);config['fileSizes']['index.pck']=len(title_data)
html=re.sub(r'const GODOT_CONFIG = .*?;\n','const GODOT_CONFIG = '+json.dumps(config,separators=(',',':'))+';\n',html,count=1)
# Exactly retain the graphics loss handling and versioned engine asset.
assert "awHandleGraphicsLoss" in html and "awGraphicsScale" in html
write('play.html',html.encode());changed.append('play.html')
manifest={'schema':2,'version':version,'mode':'progressive','title':title,'pack':patch,'wasm':wasm,'native':{'bytes':native.stat().st_size,'sha256':sha(native.read_bytes())}}
write('parts-manifest.json',(json.dumps(manifest,indent=2)+'\n').encode());changed.append('parts-manifest.json')
landing=read('index.html').decode().replace('FIELD ACCESS / ALPHA 0.114','FIELD ACCESS / ALPHA 0.115');write('index.html',landing.encode());changed.append('index.html')
readme=read('README.md').decode()
readme='# AWEntities: IRREGULAR — 0.115 Alpha / ORDINARY HOURS\n\nAnimated destination/time contradictions, expanded Meridian exchange, and an optional playable post-Episode Zero interlude.\n\n'+readme
write('README.md',readme.encode());changed.append('README.md')
checks=json.loads(read('pages-sha256.json'))
for f in changed:checks[f]=sha((out/f).read_bytes())
write('pages-sha256.json',(json.dumps(checks,indent=2,sort_keys=True)+'\n').encode());changed.append('pages-sha256.json')
(out.parent/'changed-pages.json').write_text(json.dumps(changed,indent=2))
print(json.dumps({'media':patch['size'],'title':title['size'],'unchanged_members':unchanged,'media_delta_uncompressed':len(extra),'media_delta_compressed':len(compressed),'new_pages':len(changed),'pack_loader':name,'verified_prior_paths':len(old_rows)+len(old_title_rows),'missing':len(missing)}))
