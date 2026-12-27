"""First-party non-musical procedural sound design, no third-party samples or music.
Deterministic filtered noise, transient resonances and mechanical textures.
"""
from pathlib import Path
import hashlib,json,wave
import numpy as np
from scipy.signal import butter,sosfilt
R=Path(__file__).resolve().parents[2];O=R/'assets/sfx';fs=24000;r=np.random.default_rng(42206);records=[]
def noise(t,lo,hi):
 n=r.normal(0,1,len(t));s=butter(2,[lo,hi],btype='bandpass',fs=fs,output='sos');v=sosfilt(s,n);return v/max(1e-6,np.max(np.abs(v)))
def env(t,attack,decay):return np.minimum(1,t/attack)*np.exp(-t/decay)
def write(name,x):
 x=np.nan_to_num(x);peak=float(np.max(np.abs(x)));x=x/max(1,peak/.55);p=O/(name+'.wav')
 with wave.open(str(p),'wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(fs);w.writeframes((np.clip(x,-1,1)*32767).astype('<i2').tobytes())
 records.append({'id':name,'file':str(p.relative_to(R)),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'rate':fs,'duration':len(x)/fs,'peak':float(np.max(np.abs(x))),'provenance':'original non-musical synthesized SFX (deterministic filtered noise and short mechanical resonance)'})
def t(d):return np.arange(int(d*fs))/fs
x=t(.28);write('field-step',noise(x,320,2400)*env(x,.006,.038)*.44+noise(x,70,350)*env(x,.005,.025)*.28)
x=t(.38);write('technique-memetic',noise(x,420,6100)*env(x,.03,.17)*(.20+.16*(np.sin(2*np.pi*(38+45*x)*x)>0))+noise(x,100,590)*env(x,.08,.14)*.13)
x=t(.38);write('technique-patterned',sum(noise(x,200+i*440,900+i*1100)*env(np.clip(x-i*.035,0,None),.003,.06)*.19 for i in range(4)))
x=t(.41);write('technique-astral',noise(x,120,900)*env(x,.025,.15)*.38+noise(x,1900,6300)*env(x,.07,.11)*.20)
x=t(.24);write('technique-neutral',noise(x,170,2700)*env(x,.012,.08)*.33)
x=t(.19);write('field-impact',noise(x,60,280)*env(x,.004,.048)*.47+noise(x,850,4800)*env(x,.003,.03)*.21)
x=t(.32);write('field-scan',noise(x,850,4200)*env(x,.04,.13)*(.21+.11*np.cos(np.pi*x*13)))
x=t(.30);write('field-recover',noise(x,350,2200)*env(x,.025,.12)*.15+noise(x,90,340)*env(x,.04,.12)*.15)
# Low-level seam-safe ambience: periodic filtered noise, not a musical composition.
for name,lo,hi in [('ambient-pines',80,3900),('ambient-motel',90,1650),('ambient-astral',55,660)]:
 x=t(7);v=noise(x,lo,hi);overlap=fs//2;blend=np.linspace(0,1,overlap);v[:overlap]=v[-overlap:]*(1-blend)+v[:overlap]*blend;v=v[:-overlap];v*=.13;write(name,v)
(R/'data/convergence-sfx-manifest.json').write_text(json.dumps(records,indent=2)+'\n');print('Produced',len(records),'nonmusical effects')
