"""Audit only founder-supplied audio, then create bounded game-ready derivatives.
No synthetic music or external source retrieval. Human audition remains a gate."""
import json, hashlib, math, re, subprocess, pathlib, concurrent.futures
import numpy as np
from scipy.io import wavfile
from scipy.signal import correlate
root=pathlib.Path(__file__).resolve().parent
proj=root/'AWEntities-Godot'
inventory=json.loads((root/'source-inventory.json').read_text())
# IDs, stable semantic key, title, expected BPM, intended level, loop, actual placement.
rows=[
(10,'starter','Choose Your Irregular',76,-18,True,'live'),
(12,'emergency','Containment Breach',144,-16,True,'prepared'),
(13,'stability','A Moment of Stability',68,-19,True,'live'),
(14,'architecture','The Building Has Changed',84,-18,True,'live'),
(15,'containment','Containment Protocol',120,-17,True,'prepared'),
(16,'rival_theme','The Other Candidate',116,-17,True,'live'),
(17,'research','Classified Material',90,-18,True,'live'),
(18,'revelation','Departmental Secrets',78,-19,True,'live'),
(19,'ending','Orientation Complete',92,-17,False,'live'),
(20,'astral','Geometry Without Matter',96,-19,True,'live'),
(21,'intelligence','WE_THEY_YOU',60,-20,True,'live'),
(22,'nonhostile','Formless Mind',108,-19,True,'alias_candidate'),
(23,'astral_wild','PARACAUSAL',160,-15,True,'live'),
(25,'unobservable','The Unobservable',54,-20,True,'live'),
(26,'astral_guardian','Axiom of Violence',168,-14,True,'prepared'),
(27,'return','Return to Material Form',72,-18,False,'live')]
mapping={title+'.wav':(n,key,title,bpm,lufs,loop,placement) for n,key,title,bpm,lufs,loop,placement in rows}
actual_music=proj/'assets/music';pending=root/'prepared';actual_music.mkdir(exist_ok=True);pending.mkdir(exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def ebu(path):
 c=subprocess.run(['ffmpeg','-hide_banner','-nostats','-i',str(path),'-af','ebur128=peak=true','-f','null','-'],capture_output=True,text=True,check=True)
 s=c.stderr.rsplit('Summary:',1)[-1]
 def val(regex):
  m=re.search(regex,s);return float(m.group(1)) if m and m.group(1) not in ('-inf','inf') else None
 return {'lufs':val(r'I:\s*(-?\d+(?:\.\d+)?) LUFS'),'lra':val(r'LRA:\s*(-?\d+(?:\.\d+)?) LU'),'peak':val(r'Peak:\s*(-?\d+(?:\.\d+)?) dBFS')}
def read_pcm(path):
 rate,a=wavfile.read(path);assert rate==48000 and a.shape[1]==2 and a.dtype==np.int16
 return rate,a.astype(np.float32)/32768
def compact_features(a,rate):
 # 100ms time resolution; 24 logarithmically spaced bands, normalized by
 # relative spectrum, plus RMS. No definitive BPM or musical-key claim.
 hop=4800;n=len(a)//hop;bands=np.geomspace(35,20000,25)
 frames=a[:n*hop].mean(axis=1).reshape(n,hop)
 win=np.hanning(hop).astype(np.float32)
 spectrum=np.abs(np.fft.rfft(frames*win,axis=1));freq=np.fft.rfftfreq(hop,1/rate)
 features=[]
 for lo,hi in zip(bands[:-1],bands[1:]):
  mask=(freq>=lo)&(freq<hi);features.append(np.log1p(np.mean(spectrum[:,mask],axis=1)) if mask.any() else np.zeros(n))
 spec=np.stack(features,axis=1);spec-=spec.mean(axis=1,keepdims=True);spec/=np.maximum(np.linalg.norm(spec,axis=1,keepdims=True),1e-5)
 rms=np.sqrt(np.mean(frames**2,axis=1))
 onset=np.maximum(0,np.diff(np.log1p(spectrum),axis=0)).mean(axis=1)
 return spec,rms,onset
def tempo(onset):
 # 10 Hz envelope gives only coarse tempo evidence; use separate 20ms flux
 # proxy for plausible BPM candidates rather than reporting certainty.
 if len(onset)<20:return []
 ac=correlate(onset-onset.mean(),onset-onset.mean(),mode='full')[len(onset)-1:]
 peaks=[(float(ac[i]/max(ac[0],1e-9)),round(600/i,1)) for i in range(3,13) if i<len(ac)-1 and ac[i]>=ac[i-1] and ac[i]>=ac[i+1]]
 return [{'bpm':b,'relativeAutocorrelation':round(c,3)} for c,b in sorted(peaks,reverse=True)[:4]]
def audit(f):
 path=root/'masters'/f['title'];assert path.stat().st_size==f['size'],f
 rate,a=read_pcm(path)
 tags=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_format','-show_streams','-of','json',str(path)]))
 tags=tags['format'].get('tags',{})
 lv=ebu(path);spec,rms,onset=compact_features(a,rate)
 # threshold -55dB RMS, not a perceptual onset; remove only confirmed quiet tail.
 active=np.flatnonzero(rms>10**(-55/20))
 startblock=max(0,int(active[0])-1) if len(active) else 0
 endblock=min(len(rms),int(active[-1])+2) if len(active) else len(rms)
 v={'source':{'filename':f['title'],'id':f['id'],'size':f['size'],'sha256':sha(path)},'duration':len(a)/rate,'rate':rate,'channels':2,'codec':'pcm_s16le','bits':16,'embeddedTags':tags,'sourceLUFS':lv['lufs'],'sourceTruePeak':lv['peak'],'sourceLRA':lv['lra'],'sampleClippedCount':int(np.count_nonzero(abs(a)>=.999969)),'leadingSilenceApprox':startblock/10,'trailingSilenceApprox':(len(rms)-endblock)/10,'tempoCandidatesCoarse':tempo(onset),'tempoStatus':'coarse onset correlation, not verified BPM','vocalStatus':'not automatically established','auditionStatus':'human audible inspection pending','originalPreserved':True,'credit':'RESONANCE — GreenKappa Labs','distribution':'founder-supplied recording; distribution qualification pending'}
 row=mapping.get(f['title'])
 if not row:
  v.update({'status':'SOURCE_RECEIVED_PENDING_IDENTITY','limitation':'Track 011 intentionally held per founder directive despite matching filename.' if f['title']=='The Astral Plane.wav' else 'Extra unassigned recording; no authoritative mapping.'})
  return v
 n,key,title,bpm,target,loop,placement=row
 v.update({'id':f'AWE-OST-{n:03d}','key':key,'title':title,'targetBpm':bpm,'intendedLufs':target,'status':'SOURCE_QUALIFIED_AUDIBLE_PENDING','placement':placement})
 if placement=='alias_candidate':v['mapping']='Inferred potential AWE-OST-022 alternate title; not confirmed or active'
 # AC+feature selection: choose start/end with similar short spectra and loudness
 # within bounded intro/tail windows, retaining at least 20s or half the track.
 lead=startblock*4800;end=min(len(a),endblock*4800)
 a=a[lead:end]
 gain=min(target-lv['lufs'],-1.2-lv['peak']) if lv['lufs'] is not None and lv['peak'] is not None else 0
 a*=10**(gain/20)
 meta={'enabled':False}
 if loop:
  spec2,rms2,_=compact_features(a,rate);nframes=len(rms2)
  candidates=[]
  for i in range(max(12,int(nframes*.025)),min(int(nframes*.24),280),2):
   for j in range(max(i+int(max(200,nframes*.42)),int(nframes*.70)),min(nframes-5,int(nframes*.98)),2):
    # compare pre-boundary spectral/rms context, favor earlier start and longer loop
    ds=float(np.mean(np.sum((spec2[i-6:i]-spec2[j-6:j])**2,axis=1)))
    dr=abs(math.log((float(rms2[i])+1e-5)/(float(rms2[j])+1e-5)))
    score=ds+.32*dr+.08*i/nframes+.04*(nframes-j)/nframes
    candidates.append((score,i,j))
  score,i,j=min(candidates)
  begin=i*4800;stop=j*4800;fade=11520
  assert begin>fade and stop>begin+fade
  # Blend tail into the exact pre-loop context to maintain decoded continuity.
  out=a[:stop].copy();w=(.5-.5*np.cos(np.linspace(0,math.pi,fade,dtype=np.float32)))[:,None]
  out[-fade:]=out[-fade:]*(1-w)+a[begin-fade:begin]*w
  a=out;meta={'enabled':True,'startSample':begin,'endSample':stop,'startSec':begin/rate,'endSec':stop/rate,'crossfadeSamples':fade,'sourceStartSec':(lead+begin)/rate,'sourceEndSec':(lead+stop)/rate,'featureMismatchScore':round(score,5),'loopVerified':False,'scope':'objective feature match and decoded seam; human musical continuity audition pending'}
 elif key=='return':
  # retain opening and a short deliberate exit; no mandatory 38-second transition.
  a=a[:rate*9].copy()
  fade=min(rate*2,len(a));a[-fade:]*=np.linspace(1,0,fade,dtype=np.float32)[:,None];v['excerpt']={'durationSec':len(a)/rate,'sourceStartSec':lead/rate,'purpose':'optional dimensional transition, no progression wait'}
 # Save only the active game assets to runtime; future tracks separate.
 dest=(actual_music if placement=='live' else pending)/(key+'.ogg')
 subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','f32le','-ar',str(rate),'-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','4.5',str(dest)],input=a.astype('<f4').tobytes(),check=True)
 decoded=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(dest),'-f','f32le','-ar',str(rate),'-ac','2','pipe:1']),np.float32).reshape(-1,2)
 runtime=ebu(dest)
 if loop:
  start,stop=meta['startSample'],meta['endSample']
  stop=min(stop,len(decoded));assert stop>start+fade
  seam=float(np.max(abs(decoded[start]-decoded[stop-1])))
  near=np.concatenate([decoded[start-400:start+400],decoded[stop-400:stop]],axis=0)
  # Exclude concatenation junction from adjacent sample reference.
  dif=np.concatenate([np.abs(np.diff(decoded[start-400:start+400],axis=0)).ravel(),np.abs(np.diff(decoded[stop-400:stop],axis=0)).ravel()])
  threshold=float(np.percentile(dif,99))
  meta.update({'endSample':stop,'endSec':stop/rate,'decodedSeamDelta':seam,'local99thAdjacentDelta':threshold,'signalContinuityVerified':bool(seam<=max(.015,threshold*2))})
 v.update({'status':'RUNTIME_PREPARED' if placement!='alias_candidate' else 'RUNTIME_PREPARED_ALIAS_PENDING','loop':meta,'asset':str(dest.relative_to(proj)) if placement=='live' else 'prepared/'+dest.name,'sha256':sha(dest),'runtimeBytes':dest.stat().st_size,'runtimeSamples':len(decoded),'runtimeDuration':len(decoded)/rate,'gainDb':round(gain,2),'runtimeLUFS':runtime['lufs'],'runtimeTruePeak':runtime['peak'],'runtimeLRA':runtime['lra']})
 return v
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
 done=[]
 for v in pool.map(audit,inventory):
  done.append(v);print(v.get('id','UNASSIGNED'),v['source']['filename'],v['status'],v.get('runtimeBytes',0),flush=True)
(root/'wave2-audit.json').write_text(json.dumps(done,indent=2))
old=json.loads((proj/'data/soundtrack-manifest.json').read_text())
# 011 remains SOURCE_PENDING as explicitly directed even though candidate file exists.
old += [v for v in done if v.get('id')]
old += [{'id':'AWE-OST-011','key':'astral_pending','title':'The Astral Plane','status':'SOURCE_PENDING','loop':{'enabled':False},'limitation':'Matching-name recording exists; founder explicitly reserves 011, no final assignment. Geometry Without Matter is the approved temporary exploration cue.'},{'id':'AWE-OST-024','key':'ancient','title':'Outside the Hierarchy','status':'SOURCE_PENDING','loop':{'enabled':False},'limitation':'No yet-identified recording in the supplied directory.'}]
old.sort(key=lambda v:v['id'])
assert len(old)==27
(proj/'data/soundtrack-manifest.json').write_text(json.dumps(old,indent=2))
print('Registered',len(old),'canonical IDs.',sum(v.get('runtimeBytes',0) for v in done if v.get('placement')=='live'),'active asset bytes')
