"""Preserve founder original; render only location-neutral projection/return clips."""
import subprocess,hashlib,json,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2];src=Path(sys.argv[1]);sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dest=root/'assets/cinematics/kinesis-transition';dest.mkdir(parents=True,exist_ok=True)
rows=[]
for i,k in enumerate(['project','return']):
 p=dest/(k+'.ogv')
 subprocess.run(['ffmpeg','-v','error','-y','-i',str(src),'-ss',str(i*1.5),'-t','1.5','-an','-vf','scale=720:432','-c:v','libtheora','-q:v','7','-pix_fmt','yuv420p',str(p)],check=True)
 rows.append({'key':k,'file':str(p.relative_to(root)),'sha256':sha(p),'start':i*1.5,'duration':1.5})
(root/'data/kinesis-transition.json').write_text(json.dumps({'source':{'filename':src.name,'driveID':'1AFeDwDaLkXR4k3-OBkUneFJdOrSZj_Fn','sha256':sha(src)},'derivatives':rows,'note':'Location-independent original threshold transition. First-visit/origin-specific footage reserved; actual player appearance remains visible through native afterimage.'},indent=2))
