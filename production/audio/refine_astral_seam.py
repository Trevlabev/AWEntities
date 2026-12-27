import pathlib,json,hashlib,subprocess,re
import numpy as np
from scipy.io import wavfile
root=pathlib.Path('.')
audit=json.loads((root/'wave2-audit.json').read_text());row=next(v for v in audit if v.get('key')=='astral_wild')
rate,pcm=wavfile.read(root/'masters/PARACAUSAL.wav')
a=pcm.astype(np.float32)/32768*10**(row['gainDb']/20)
lead=round(row['leadingSilenceApprox']*rate);a=a[lead:]
s=row['loop']['startSample'];e=row['loop']['endSample'];fade=row['loop']['crossfadeSamples']
out=root/'AWEntities-Godot/assets/music/astral_wild.ogg'
trial=root/'astral-seam-trial.ogg';best=(10,None,None,None)
# Adjust by at most 12ms either direction, matching exact local waveform step;
# this keeps the measured beat/phrase boundary effectively unchanged.
scores=np.max(abs(np.diff(a[s-576:s+577],axis=0)),axis=1)
choices=np.argsort(scores)
used=[]
for idx in choices:
 shift=int(idx-575)
 if any(abs(shift-o)<18 for o in used):continue
 used.append(shift);start=s+shift;end=e+shift
 w=(.5-.5*np.cos(np.linspace(0,np.pi,fade,dtype=np.float32)))[:,None]
 data=a[:end].copy();data[-fade:]=data[-fade:]*(1-w)+a[start-fade:start]*w
 subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','f32le','-ar','48000','-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','4.5',str(trial)],input=data.astype('<f4').tobytes(),check=True)
 d=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(trial),'-f','f32le','-ar','48000','-ac','2','pipe:1']),np.float32).reshape(-1,2);stop=min(end,len(d));seam=float(np.max(np.abs(d[start]-d[stop-1])))
 if seam<best[0]:best=(seam,start,stop,trial.read_bytes())
 if seam<.02 or len(used)>=8:break
seam,s,e,data=best;out.write_bytes(data)
row['loop'].update(startSample=s,endSample=e,startSec=s/rate,endSec=e/rate,sourceStartSec=(lead+s)/rate,sourceEndSec=(lead+e)/rate,decodedSeamDelta=seam,signalContinuityVerified=seam<.07,scope='Boundary offset under 12 ms, exact decoded seam refined; audition pending')
row.update(sha256=hashlib.sha256(data).hexdigest(),runtimeBytes=len(data),runtimeSamples=e,runtimeDuration=e/rate)
(root/'wave2-audit.json').write_text(json.dumps(audit,indent=2));p=root/'AWEntities-Godot/data/soundtrack-manifest.json';m=json.loads(p.read_text());m=[row if v.get('key')=='astral_wild' else v for v in m];p.write_text(json.dumps(m,indent=2));print('Refined PARACAUSAL seam',seam,'trials',len(used))
