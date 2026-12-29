"""Technical derivation of founder-produced KINESIS recordings and authored films.
The original files remain unmodified. Human musical audition is explicitly pending."""
from pathlib import Path
import sys,json,hashlib,subprocess,math,re,concurrent.futures
import numpy as np
from scipy.io import wavfile
from importlib.machinery import SourceFileLoader
root=Path(sys.argv[2]).resolve();root.mkdir(parents=True,exist_ok=True)
proj=Path(__file__).resolve().parents[2]
source=Path(sys.argv[1]).resolve()
p=SourceFileLoader('wave3',str(proj/'production/audio/prepare_wave3_direct.py')).load_module()
def sha(f):return hashlib.sha256(f.read_bytes()).hexdigest()
rows=[
 ('channel_zero','Channel_Reveal.mp4','Channel Zero (Reveal) (Start at roughly 8 seconds in).wav','Channel Zero (Battle).wav',8.0,'boss','AWE-064'),
 ('phantaxis','Phantaxis_Reveal.mp4','Phantaxis (Reveal).wav','Phantaxis_ (Boss Battle).wav',2.0,'astral_guardian','AWE-110'),
 ('broadcastor','Broadcastor_Reveal.mp4','Broadcaster (Reveal).wav','Broadcaster (Boss Battle).wav',4.5,'dark_guardian','AWE-039')
]
def work(row):
 key,movie,reveal,battle,start,kind,id=row
 film=root/(key+'-reveal.ogv')
 subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(source/movie),'-vf','scale=960:540:flags=lanczos,pad=960:576:0:18:color=black','-an','-r','24','-c:v','libtheora','-q:v','8','-pix_fmt','yuv420p',str(film)],check=True)
 probe=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(film)]))
 v=next(s for s in probe['streams'] if s['codec_type']=='video');seconds=float(probe['format']['duration']);assert 9.9<=seconds<=10.1
 src=source/reveal;rate,raw=wavfile.read(src);assert rate==48000
 a=raw[int(start*rate):int((start+seconds)*rate)].astype(np.float32)/32768
 assert len(a)>=int(seconds*rate)-100
 metrics=p.loudness(src);gain=min(-15-float(metrics['input_i']),-1.5-float(metrics['input_tp']))
 a*=10**(gain/20);fade=int(rate*.035);a[:fade]*=np.linspace(0,1,fade,dtype=np.float32)[:,None];tail=int(rate*.25);a[-tail:]*=np.linspace(1,0,tail,dtype=np.float32)[:,None]
 cue=root/(key+'_reveal.ogg');subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar','48000','-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a','5',str(cue)],input=a.astype('<f4').tobytes(),check=True)
 cue_loud=p.loudness(cue)
 song=root/(key+'_battle.ogg');battle_meta=p.prepare(source/battle,song,-14)
 battle_meta.update({'key':key+'_battle','title':key.replace('_',' ').title()+' — Battle','credit':'RESONANCE — GreenKappa Labs','status':'TECHNICAL_LOOP_CANDIDATE'})
 print(key,'film',film.stat().st_size,'cue',cue.stat().st_size,'battle',song.stat().st_size,'loop',battle_meta['loop'],flush=True)
 return {'key':key,'battleKind':kind,'entity':id,'film':{'source':movie,'source_sha256':sha(source/movie),'derivative':film.name,'sha256':sha(film),'size':film.stat().st_size,'duration':seconds,'width':int(v['width']),'height':int(v['height']),'codec':v['codec_name']},'reveal':{'key':key+'_reveal','source':{'filename':reveal,'sha256':sha(src),'size':src.stat().st_size},'runtime':cue.name,'sha256':sha(cue),'duration':len(a)/rate,'sourceStartSec':start,'sourceEndSec':start+len(a)/rate,'gainDb':gain,'runtimeLUFS':float(cue_loud['input_i']),'runtimeTruePeak':float(cue_loud['input_tp']),'loop':{'enabled':False},'credit':'RESONANCE — GreenKappa Labs','status':'TECHNICAL_EXCERPT_CANDIDATE','auditionStatus':'human audible inspection pending'},'battle':battle_meta}
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as ex:results=list(ex.map(work,rows))
(root/'boss-media-manifest.json').write_text(json.dumps(results,indent=2))
