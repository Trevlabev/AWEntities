"""Original non-musical institutional instrument sound effects. Deterministic source."""
import math,random,struct,wave,pathlib,hashlib,json
OUT=pathlib.Path(__file__).resolve().parents[2]/'assets/sfx';OUT.mkdir(exist_ok=True)
rate=22050
manifest={}
for key,duration in [('bind-field',0.76),('bind-accepted',1.06),('bind-rejected',0.66)]:
    rnd=random.Random(312+len(key));samples=[];filtered=0.0
    for i in range(round(duration*rate)):
        t=i/rate; n=rnd.uniform(-1,1);filtered=.91*filtered+.09*n
        ticks=[(0,.13),(.24,.09),(.49,.07)] if key=='bind-field' else [(0,.22),(.08,.13),(.31,.06)] if key=='bind-accepted' else [(0,.23),(.12,.18),(.19,.13)]
        transient=sum(a*math.exp(-(t-at)*58)*(n-filtered) for at,a in ticks if t>=at)
        env=min(1,t/.025)*max(0,1-t/duration)**1.5
        hum=filtered*env*(.28 if key=='bind-field' else .16)
        # Broadband resonator and relay impacts, no melodic material.
        rotor=math.sin(2*math.pi*(68*t+90*t*t))*env*filtered*.17
        samples.append(max(-.8,min(.8,transient+hum+rotor)))
    p=OUT/(key+'.wav')
    with wave.open(str(p),'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes(b''.join(struct.pack('<h',round(s*32767)) for s in samples))
    manifest[key]={'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'duration':duration,'rate':rate,'origin':'First-party deterministic synthesized non-musical relay and resonance effects'}
(OUT/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
