"""Technical candidate for the founder's Direct Exposure recordings.
Use local supplied WAVs only; no generation or third-party retrieval.
Actual musical audition and release permission remain separate gates.
"""
import argparse, hashlib, json, math, pathlib, re, subprocess
import numpy as np
from scipy.io import wavfile
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def loudness(path):
    p=subprocess.run(['ffmpeg','-hide_banner','-nostats','-i',str(path),'-af','loudnorm=I=-17:TP=-1:LRA=11:print_format=json','-f','null','-'],capture_output=True,text=True,check=True)
    return json.loads(re.search(r'\{\s*"input_i".*?\}',p.stderr,re.S).group())
def prepare(source,output,target=-17):
    rate,raw=wavfile.read(source)
    assert rate==48000 and raw.dtype==np.int16 and raw.ndim==2 and raw.shape[1]==2
    a=raw.astype(np.float32)/32768; hop=4800
    # Stereo RMS (not mono cancellation); spectral similarity of mono mix.
    n=len(a)//hop
    rms=np.sqrt(np.mean(a[:n*hop].reshape(n,hop,2)**2,axis=(1,2)))
    active=np.flatnonzero(rms>10**(-55/20));assert active.size
    lead=max(0,int(active[0])-1)*hop;end=min(len(a),(int(active[-1])+2)*hop)
    a=a[lead:end]
    measured=loudness(source);gain=min(target-float(measured['input_i']),-1.5-float(measured['input_tp']))
    a*=10**(gain/20)
    n=len(a)//hop;frames=a[:n*hop].mean(axis=1).reshape(n,hop)
    amp=np.sqrt(np.mean(a[:n*hop].reshape(n,hop,2)**2,axis=(1,2)))
    spec=np.abs(np.fft.rfft(frames*np.hanning(hop),axis=1));freq=np.fft.rfftfreq(hop,1/rate)
    bands=np.geomspace(35,20000,25);features=[]
    for lo,hi in zip(bands[:-1],bands[1:]):
        mask=(freq>=lo)&(freq<hi);features.append(np.log1p(spec[:,mask].mean(axis=1)) if mask.any() else np.zeros(n))
    feat=np.stack(features,axis=1);feat-=feat.mean(axis=1,keepdims=True);feat/=np.maximum(np.linalg.norm(feat,axis=1,keepdims=True),1e-6)
    best=(1000,0,0)
    for i in range(max(12,int(n*.025)),min(int(n*.24),280),2):
        for j in range(max(i+int(max(200,n*.42)),int(n*.70)),min(n-5,int(n*.98)),2):
            ds=float(np.mean(np.sum((feat[i-6:i]-feat[j-6:j])**2,axis=1)))
            dr=abs(math.log((float(amp[i])+1e-5)/(float(amp[j])+1e-5)))
            score=ds+.32*dr+.08*i/n+.04*(n-j)/n
            if score<best[0]:best=(score,i,j)
    score,i,j=best;start=i*hop;stop=j*hop;fade=11520
    assert start>fade and stop>start+fade
    out=a[:stop].copy();w=(.5-.5*np.cos(np.linspace(0,math.pi,fade,dtype=np.float32)))[:,None]
    out[-fade:]=out[-fade:]*(1-w)+a[start-fade:start]*w
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','f32le','-ar',str(rate),'-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','4.5',str(output)],input=out.astype('<f4').tobytes(),check=True)
    decoded=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(output),'-f','f32le','-ar',str(rate),'-ac','2','pipe:1']),np.float32).reshape(-1,2)
    stop=min(stop,len(decoded));seam=float(np.max(abs(decoded[start]-decoded[stop-1])))
    threshold=float(np.percentile(np.concatenate([np.abs(np.diff(decoded[start-400:start+400],axis=0)).ravel(),np.abs(np.diff(decoded[stop-400:stop],axis=0)).ravel()]),99))
    runtime=loudness(output)
    return dict(source={'filename':source.name,'sha256':sha(source),'size':source.stat().st_size},sourceLUFS=float(measured['input_i']),sourceTruePeak=float(measured['input_tp']),sourceLRA=float(measured['input_lra']),sampleClippedCount=int(np.count_nonzero(np.abs(raw.astype(np.int32))>=32767)),rate=rate,channels=2,codec='pcm_s16le',bits=16,sourceDuration=len(raw)/rate,originalPreserved=True,sha256=sha(output),runtimeBytes=output.stat().st_size,runtimeSamples=len(decoded),runtimeDuration=len(decoded)/rate,runtimeLUFS=float(runtime['input_i']),runtimeTruePeak=float(runtime['input_tp']),runtimeLRA=float(runtime['input_lra']),gainDb=gain,loop={'enabled':True,'startSample':start,'endSample':stop,'startSec':start/rate,'endSec':stop/rate,'crossfadeSamples':fade,'featureMismatchScore':score,'decodedSeamDelta':seam,'local99thAdjacentDelta':threshold,'signalContinuityVerified':bool(seam<=max(.015,threshold*2)),'loopVerified':False,'scope':'numerical candidate; musical audition pending'},auditionStatus='human audible inspection pending')
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('masters',type=pathlib.Path);p.add_argument('out',type=pathlib.Path);a=p.parse_args();a.out.mkdir(parents=True,exist_ok=True)
    rows=[]
    for index,name in enumerate(['Direct Exposure.wav','Direct Exposure (1).wav']):
        row=prepare(a.masters/name,a.out/f'direct-exposure-take-{index}.ogg');row['candidateFile']=f'direct-exposure-take-{index}.ogg';rows.append(row)
    (a.out/'direct-exposure-audit.json').write_text(json.dumps(rows,indent=2))
    for row in rows:print(row['source']['filename'],row['sampleClippedCount'],row['runtimeLUFS'],row['runtimeTruePeak'],row['loop'])
