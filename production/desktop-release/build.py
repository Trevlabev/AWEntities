#!/usr/bin/env python3
"""Build full, offline Windows and universal macOS packages from one exact
qualified Godot PCK and previously verified, matching Godot platform runtimes.
No download, signing bypass or release publication. The operator publishes
only after the output digests and extracted payloads pass.
"""
from pathlib import Path
import argparse, hashlib, json, os, plistlib, re, shutil, struct, subprocess, zipfile
ROOT=Path(__file__).resolve().parents[2]
def digest(stream):
 h=hashlib.sha256()
 for chunk in iter(lambda:stream.read(1024*1024),b""):h.update(chunk)
 return h.hexdigest()
def sha(path):
 with path.open('rb') as fp:return digest(fp)
def run(args,**kw):
 subprocess.run([str(x) for x in args],check=True,**kw)
def extractor(seven,pkg,name):
 p=subprocess.Popen([seven,'x','-so',str(pkg),name],stdout=subprocess.PIPE)
 actual=digest(p.stdout);p.stdout.close()
 if p.wait():raise RuntimeError("Independent NSIS extraction failed")
 return actual
def windows(a,pck_sha):
 w=a.output/'windows';w.mkdir(parents=True,exist_ok=True)
 for n in ['AWEntities.exe','GODOT-LICENSE.txt','GODOT-COPYRIGHT.txt']:
  shutil.copy2(a.windows_runtime/n,w/n)
 shutil.copy2(ROOT/'packaging/windows/installer.ico',w/'installer.ico')
 link=w/'AWEntities.pck'
 if link.exists():
  if sha(link)!=pck_sha:raise RuntimeError('Refuse to overwrite mismatched staged PCK')
 else:os.link(a.pack,link)
 template=(ROOT/'packaging/windows/AWEntities.nsi').read_text()
 version=re.search(r'OutFile "AWEntities-IRREGULAR-([0-9.]+)-Setup.exe"',template).group(1)
 template=template.replace(version,a.version)
 template=re.sub(r'\([0-9.]+ Alpha / [^)]+\)',f'({a.version} Alpha / {a.milestone})',template)
 (w/'AWEntities.nsi').write_text(template)
 env=os.environ.copy()
 if a.nsis_dir:env['NSISDIR']=str(a.nsis_dir)
 run([a.makensis,'-V2','AWEntities.nsi'],cwd=w,env=env)
 pkg=w/f'AWEntities-IRREGULAR-{a.version}-Setup.exe'
 run([a.sevenzip,'t',str(pkg)])
 assert extractor(a.sevenzip,pkg,'AWEntities.pck')==pck_sha
 assert extractor(a.sevenzip,pkg,'AWEntities.exe')==sha(w/'AWEntities.exe')
 for n in ['GODOT-LICENSE.txt','GODOT-COPYRIGHT.txt']:
  assert extractor(a.sevenzip,pkg,n)==sha(w/n)
 return {'platform':'Windows x64 NSIS','file':str(pkg.relative_to(a.output)),'bytes':pkg.stat().st_size,'sha256':sha(pkg),'pck_sha256':pck_sha,'runtime_sha256':sha(w/'AWEntities.exe'),'validation':'full extraction and CRC verified; unsigned; physical launch pending'}
def mac(a,pck_sha):
 pkg=a.output/f'AWEntities-IRREGULAR-{a.version}-macOS.zip'
 with zipfile.ZipFile(a.mac_template) as src,zipfile.ZipFile(pkg,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=3,allowZip64=True) as dst:
  for i in src.infolist():
   n=i.filename
   if not n.startswith('AWEntities- IRREGULAR.app/'):continue # no stale developer readme or old package notes
   if n.endswith('.pck'):
    dst.write(a.pack,n,compress_type=zipfile.ZIP_DEFLATED,compresslevel=3)
   elif n.endswith('/Info.plist'):
    data=plistlib.loads(src.read(i));data['CFBundleShortVersionString']=a.version+'.0';data['CFBundleVersion']=a.version+'.0';dst.writestr(i,plistlib.dumps(data))
   else:
    with src.open(i) as fi,dst.open(i,'w',force_zip64=True) as fo:shutil.copyfileobj(fi,fo,1024*1024)
  dst.writestr('INSTALL-MACOS.txt',f'AWEntities: IRREGULAR {a.version} / {a.milestone} — development alpha. Extract the ZIP and move the app to Applications. Unsigned/unnotarized; explicit macOS Privacy & Security approval may be necessary. Do not disable Gatekeeper. Saved cases are stored separately. Universal Intel and Apple Silicon; physical launch not independently qualified.')
 with zipfile.ZipFile(a.mac_template) as src,zipfile.ZipFile(pkg) as dst:
  assert dst.testzip() is None
  p=next(x for x in dst.namelist() if x.endswith('.pck'));m=next(x for x in dst.namelist() if '/MacOS/' in x)
  with dst.open(p) as f:assert digest(f)==pck_sha
  with src.open(m) as f:expected=digest(f)
  with dst.open(m) as f:assert digest(f)==expected
  assert (dst.getinfo(m).external_attr>>16)&0o111
  with dst.open(m) as f:
   magic,n=struct.unpack('>II',f.read(8));assert magic in (0xcafebabe,0xcafebabf)
   entry=20 if magic==0xcafebabe else 32
   cpus=[struct.unpack('>I',f.read(entry)[:4])[0] for _ in range(n)]
   assert {0x01000007,0x0100000c}.issubset(cpus)
 return {'platform':'macOS universal app ZIP','file':pkg.name,'bytes':pkg.stat().st_size,'sha256':sha(pkg),'pck_sha256':pck_sha,'runtime_sha256':expected,'validation':'ZIP CRC, exact PCK/runtime, executable bit and Intel/ARM64 Mach-O verified; unsigned/unnotarized; physical launch pending'}
def main():
 p=argparse.ArgumentParser()
 p.add_argument('--pack',required=True,type=Path);p.add_argument('--version',required=True);p.add_argument('--milestone',required=True);p.add_argument('--output',required=True,type=Path)
 p.add_argument('--windows-runtime',required=True,type=Path);p.add_argument('--mac-template',required=True,type=Path)
 p.add_argument('--makensis',required=True);p.add_argument('--sevenzip',required=True);p.add_argument('--nsis-dir',type=Path);p.add_argument('--platform',choices=['windows','mac','both'],default='both')
 a=p.parse_args();a.pack=a.pack.resolve();a.output=a.output.resolve();a.windows_runtime=a.windows_runtime.resolve();a.mac_template=a.mac_template.resolve()
 assert re.fullmatch(r'\d+\.\d+',a.version),'expected major.minor'
 assert f'config/version="{a.version}.0-alpha"' in (ROOT/'project.godot').read_text(),'version must match exact project'
 a.output.mkdir(parents=True,exist_ok=True);pck_sha=sha(a.pack)
 results=[]
 if a.platform in ['windows','both']:results.append(windows(a,pck_sha))
 if a.platform in ['mac','both']:results.append(mac(a,pck_sha))
 (a.output/f'package-proof-{a.platform}.json').write_text(json.dumps({'version':a.version,'milestone':a.milestone,'pack_sha256':pck_sha,'packages':results},indent=2)+'\n')
 for row in results:print(row)
if __name__=='__main__':main()
