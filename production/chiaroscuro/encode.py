from pathlib import Path
import subprocess as s,json,hashlib
R=Path(__file__).resolve().parent;root=R.parent;dest=R/'integration/assets/cinematics/hybrid'
items={
 'opening':(root/'chiaroscuro/refined/renders/Opening-silent.mp4',root/'The Irregular (OPENING CINEMATIC).wav',0.,60.),
 'return':(root/'chiaroscuro/refined/renders/Closing-silent.mp4',root/'The Things We Keep (CLOSING TRACK).wav',117.,60.),
 'whisplet':(root/'hybrid/renders/Whisplet-silent.mp4',root/'FIRST RESONANCE_ MEMETIC.wav',32.,24.),
 'motif':(root/'hybrid/renders/Motif-silent.mp4',root/'FIRST RESONANCE - PATTERNED.wav',2.,24.),
 'facet':(root/'hybrid/renders/Facet-silent.mp4',root/'FIRST RESONANCE_ ASTRAL.wav',75.,24.)}
from concurrent.futures import ThreadPoolExecutor
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def one(e):
 k,(v,m,start,dur)=e;out=dest/(k+'.ogv');preview=R/(k+'-scored.mp4')
 af=f'volume=-3dB,afade=t=in:st=0:d=0.55,afade=t=out:st={dur-2}:d=2'
 # Preserve full user originals. A single excerpt, not unrelated substitute music.
 base=['ffmpeg','-y','-v','error','-i',str(v),'-ss',str(start),'-i',str(m),'-map','0:v:0','-map','1:a:0','-t',str(dur),'-af',af]
 s.run(base+['-c:v','libtheora','-q:v','6','-pix_fmt','yuv420p','-c:a','libvorbis','-q:a','5','-threads','2',str(out)],check=True)
 if k in ('opening','return'):s.run(base+['-c:v','copy','-c:a','aac','-b:a','192k','-movflags','+faststart',str(preview)],check=True)
 s.run(['ffmpeg','-v','error','-xerror','-i',str(out),'-f','null','-'],check=True)
 return k,{'path':'assets/cinematics/hybrid/'+out.name,'duration':dur,'scored':True,'sha256':sha(out),'bytes':out.stat().st_size,'source':m.name,'sourceSha256':sha(m),'sourceStartSeconds':start,'processing':af}
with ThreadPoolExecutor(max_workers=3) as pool:rows=dict(pool.map(one,items.items()))
(R/'cinematic-runtime.json').write_text(json.dumps(rows,indent=2))
print(rows)
