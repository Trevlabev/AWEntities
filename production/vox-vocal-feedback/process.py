"""Edit user-provided VOX MEMETICA vocal stem derivatives for short game SFX.
No new music or external recording. Preserve original files; map distinct
candidate morphologies to canonical FAM-040. Peak-normalized and tapered.
"""
from pathlib import Path
import json,hashlib,subprocess,math,argparse
import numpy as np
root=Path(__file__).parent
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('source',nargs='?',type=Path,default=root/'donor-audio')
parser.add_argument('--species',choices=['legacy','all','AWE-082','AWE-099','AWE-100'],default='legacy')
parser.add_argument('--output',type=Path,default=root/'runtime')
args=parser.parse_args()
src=args.source.resolve()
manifest=json.loads((src/'manifest.json').read_text())
lookup={(d['entity'],d['event']):d for d in manifest['events']}
o=args.output.resolve();o.mkdir(parents=True,exist_ok=True)
events={'encounter':('encounter',1.05),'physical':('physical',.48),'special':('special',.84),'signature':('signature',1.05),'guard':('guard',.70),'impact_light':('impact_light',.48),'impact_heavy':('impact_heavy',.48),'bind_reject':('alert',.72),'bind_success':('binding_success',1.0),'observe':('curious',.80),'victory':('victory',1.05),'defeat':('defeat',.89)}
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
records=[]
for id,label in [('AWE-099','phonelle'),('AWE-100','polyphon'),('AWE-082','refrain')]:
 if args.species=='legacy' and id=='AWE-082':continue
 if args.species not in ['legacy','all',id]:continue
 for event,(orig,limit) in events.items():
  row=lookup[(label,orig)];p=src/row['wav']
  # Decode actual supplied sample. Preserve its original performance; choose
  # the energetic contiguous window, no disjoint phrase reconstruction.
  raw=subprocess.check_output(['ffmpeg','-v','error','-i',str(p),'-af','highpass=f=100,lowpass=f=5500','-ac','1','-ar','24000','-f','f32le','-'])
  x=np.frombuffer(raw,'<f4').copy();N=len(x);n=min(N,round(24000*limit))
  if id=='AWE-082':
   padded=np.pad(x*x,(1200,1199))
   sums=np.concatenate(([0.0],np.cumsum(padded,dtype=np.float64)))
   envelope=(sums[2400:]-sums[:-2400])/2400
  else:
   envelope=np.convolve(x*x,np.ones(2400)/2400,'same')
  if n<N:
   if id=='AWE-082':
    sums=np.concatenate(([0.0],np.cumsum(envelope,dtype=np.float64)))
    power=(sums[n:]-sums[:-n])/n
   else:power=np.convolve(envelope,np.ones(n)/n,'valid')
   start=int(np.argmax(power))
  else:start=0
  x=x[start:start+n].copy()
  fade=min(round(.025*24000),len(x)//3);end=min(round(.11*24000),len(x)//3);x[:fade]*=np.linspace(0,1,fade)**1.4;x[-end:]*=np.linspace(1,0,end)**1.8
  peak=float(np.max(abs(x)));x*=10**(-12/20)/max(peak,1e-9)
  out=o/f'{id}-{event}.ogg'
  subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar','24000','-ac','1','-i','-','-c:a','libvorbis','-q:a','5',str(out)],input=x.astype('<f4').tobytes(),check=True)
  real=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(out),'-f','f32le','-']),'<f4')
  peak_dec=20*math.log10(max(float(np.max(np.abs(real))),1e-9))
  rms=20*math.log10(max(float(np.sqrt(np.mean(real*real))),1e-9))
  assert peak_dec<-10.0 and -40<rms<-15 and len(real)>4000
  records.append({'species':id,'event':event,'source_entity':label,'source_event':orig,'source_vocal_sha256':manifest['sha256'],'source_sample_sha256':sha(p),'source_vocal_start_s':row['source_start_s'],'sample_excerpt_start_s':start/24000,'duration_s':len(real)/24000,'peak_dbfs_decoded':round(peak_dec,2),'rms_dbfs_decoded':round(rms,2),'runtime_file':out.name,'runtime_sha256':sha(out),'bytes':out.stat().st_size})
(o.parent/'manifest.json').write_text(json.dumps({'source':'user-provided VOX MEMETICA WIP vocal SFX','method':'short contiguous sample trimming, filtering, fading, peak normalization; mono 24 kHz OGG','records':records,'qualification':'decoded peak RMS length inspected; human audition pending'},indent=2)+'\n')
print('Produced',len(records),'actual vocal derivatives,',sum(r['bytes'] for r in records),'bytes')
for r in records:print(r['species'],r['event'],r['duration_s'],r['peak_dbfs_decoded'],r['rms_dbfs_decoded'])
