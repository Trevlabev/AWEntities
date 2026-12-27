"""First-party non-musical mechanical telephone ring; no sampled composition."""
import math, pathlib,random,struct,wave,json,hashlib
out=pathlib.Path(__file__).resolve().parents[2]/'assets/sfx';p=out/'phone-ring.wav'
rate=22050;duration=1.45;rng=random.Random(91);samples=[]
for i in range(round(rate*duration)):
 t=i/rate;result=0
 for start in (0,.72):
  u=t-start
  if 0<=u<.58:
   env=min(1,u/.018)*(1-u/.58)**.7
   # Mechanical ringing sound, imperfect alternating resonators, not music.
   result+=env*(.12*math.sin(2*math.pi*1263*u)+.072*math.sin(2*math.pi*1781*u)+.028*rng.uniform(-1,1))*(.55+.45*math.sin(2*math.pi*23*u)**2)
 samples.append(max(-.85,min(.85,result)))
with wave.open(str(p),'wb') as f:
 f.setnchannels(1);f.setsampwidth(2);f.setframerate(rate);f.writeframes(b''.join(struct.pack('<h',round(x*32767)) for x in samples))
m=out/'manifest.json';j=json.loads(m.read_text());j['phone-ring']={'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'duration':duration,'rate':rate,'origin':'First-party deterministic non-musical mechanical telephone sound'};m.write_text(json.dumps(j,indent=2)+'\n')
