"""Author-approved KINESIS II excerpts: only actual story events, no fabricated actor."""
import hashlib,json,subprocess,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2];src=Path(sys.argv[1])
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(src)=='e4d8224a0b4b3dc913be4b8f8779b662c4c7992ac070a0d97b7dec7c7a2b327c'
out=root/'assets/cinematics/kinesis-chapters';out.mkdir(exist_ok=True)
rows={}
for key,start,length,event in [
 ('thirteen',0,3.8,'first committed entrance to Room XIII'),
 ('astral',4,3.8,'committed motel rupture into the Astral Plane'),
 ('dark',9.8,2.1,'committed Return Switch passage to Last Street'),
 ('rhea',12.15,3.6,'new committed first Rhea partner evaluation')]:
 p=out/(key+'.ogv')
 subprocess.run(['ffmpeg','-v','error','-y','-ss',str(start),'-i',str(src),'-t',str(length),'-an','-vf','scale=960:576','-c:v','libtheora','-q:v','7','-pix_fmt','yuv420p',str(p)],check=True)
 rows[key]={'path':str(p.relative_to(root)),'offset':start,'duration':length,'sha256':sha(p),'size':p.stat().st_size,'event':event}
(root/'data/kinesis-chapters.json').write_text(json.dumps({'source':{'drive_id':'1a1b4PyhC4ah42mOjanriOSRTf5yrrWzF','source':'Other_Side.mp4','sha256':sha(src),'provenance':'First-party GreenKappa Labs, founder-provided KINESIS II production.'},'clips':rows,'behavior':'Skippable, reduced-motion bypass; presentation after committed event only; no save authority or fixed player depiction.'},indent=2)+'\n')
