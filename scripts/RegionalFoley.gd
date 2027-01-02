extends RefCounted
# Original, non-musical physical sound design. The local resonance is inferred
# from the depicted material (rain membrane, brass hinge, hollow carved wood),
# not from a song, voice sample or externally sourced recording.
# No RNG or state is shared with gameplay. Bounded cache, mono PCM, no extra
# playback channel; caller owns volume and focus behavior.
const RATE=22050
const LIMIT=18
const IDS={"AWE-067":0,"AWE-068":1,"AWE-069":2,"AWE-070":3,"AWE-091":4,"AWE-092":5}
const EVENTS=["encounter","observe","physical","special","signature","guard","impact_light","impact_heavy","bind_reject","bind_success","victory","defeat"]
var library:Dictionary={}
var order:Array=[]
func supports(id:String,event:String)->bool:return IDS.has(id) and EVENTS.has(event)
func render_master(id:String,event:String)->AudioStreamWAV:
 if not supports(id,event):return null
 var key=id+":"+event
 var code:int=IDS[id]
 var variant=float(code%2)
 var attack=event in ["physical","special","signature"]
 var guarded=event=="guard"
 var struck=event.begins_with("impact") or event=="bind_reject"
 var quiet=event=="observe" or event=="bind_success"
 var dur=.64 if struck else .82 if attack or guarded else .94 if event=="encounter" else .76
 var count=int(RATE*dur)
 var raw=PackedFloat32Array();raw.resize(count)
 var rng=RandomNumberGenerator.new();rng.seed=posmod(hash(key),2147483647)+17
 var low=0.0;var lower=0.0;var prev=0.0;var dc=0.0
 var impulses:Array=[]
 var strength=.8 if attack else 1.0 if struck else .48 if quiet else .62
 # Sparse irregular impacts excite short non-harmonic resonances: there is
 # no rhythmic loop, melody or repeated note sequence.
 var taps=3 if code<2 else 5 if code<4 else 3
 if guarded:taps+=1
 for j in range(taps):
  var when=.052+float(j)*(.092 if code<4 else .155)+rng.randf_range(-.018,.018)
  impulses.append([when,rng.randf_range(.78,1.22),rng.randf_range(.83,1.16)])
 var peak=0.001
 for i in range(count):
  var t=float(i)/RATE
  var white=rng.randf_range(-1.0,1.0)
  low=lerpf(low,white,.085 if code<2 else .19 if code<4 else .065)
  lower=lerpf(lower,low,.026)
  var high=white-low
  var rise=smoothstep(0.0,.026,t)
  var end=1.0-smoothstep(dur-.105,dur,t)
  var swell=sin(clampf(t/dur,0.0,1.0)*PI)
  var v=0.0
  if code<2:
   # A soft animal breath/purr beneath irregular drops and tension in ribs.
   # Rainward is deeper, with a longer membrane resonance.
   v=(lower*.65+low*.14+sin(TAU*(91.0-variant*26.0)*t)*lower*.18)*swell*(.35 if quiet else .55)
   for q in impulses:
    var dt=t-float(q[0])
    if dt<0.0 or dt>.22:continue
    var f=(470.0-variant*115.0)*float(q[1])
    var decay=exp(-dt*(22.0-variant*5.0))*minf(dt/.006,1.0)
    v+=decay*(sin(TAU*(f*dt+210.0*dt*dt))*.26+sin(TAU*(f*2.37*dt-135.0*dt*dt))*.083+high*.10)*float(q[2])
   if guarded:v+=lower*.35*swell
  elif code<4:
   # Short brass detents, a dry moving joint, and a low mechanical rattle.
   v=(low*.19+high*.10)*swell*(1.0 if attack or guarded else .43)
   for q in impulses:
    var dt=t-float(q[0])
    if dt<0.0 or dt>.16:continue
    var f=(990.0-variant*210.0)*float(q[1])
    var decay=exp(-dt*(38.0-variant*9.0))*minf(dt/.0025,1.0)
    v+=decay*(sin(TAU*f*dt)*.20+sin(TAU*f*1.71*dt)*.11+sin(TAU*f*2.59*dt)*.065+high*.33*exp(-dt*68.0))*float(q[2])
   if attack:v+=low*.25*swell*absf(sin(t*29.0))
  else:
   # Hollow carved structure: granular friction, creaking under a changing
   # relation and separated dull knocks. No tonal composition.
   var scrape=sin(clampf(t/dur,0.0,1.0)*PI)*(.75 if attack or guarded else .38)
   var grains=.55+.45*absf(sin(t*53.0+lower*14.0))
   v=(lower*.71+low*.19+high*.045)*scrape*grains
   for q in impulses:
    var dt=t-float(q[0])
    if dt<0.0 or dt>.28:continue
    var f=(180.0-variant*55.0)*float(q[1])
    var decay=exp(-dt*18.0)*minf(dt/.005,1.0)
    v+=decay*(sin(TAU*f*dt)*.28+sin(TAU*f*1.83*dt)*.12+low*.23)*float(q[2])
  # DC rejection and gentle amplitude limiting; keep the cue below impact FX.
  v*=rise*end*strength
  var centered=v-prev+.995*dc
  dc=centered;prev=v
  raw[i]=centered;peak=maxf(peak,absf(centered))
 var pcm=PackedByteArray();pcm.resize(count*2)
 var gain=minf(8.0,(.47 if not quiet else .31)/peak)
 for i in range(count):pcm.encode_s16(i*2,int(clampf(raw[i]*gain,-.70,.70)*32767.0))
 var cue=AudioStreamWAV.new();cue.format=AudioStreamWAV.FORMAT_16_BITS;cue.mix_rate=RATE;cue.stereo=false;cue.loop_mode=AudioStreamWAV.LOOP_DISABLED;cue.data=pcm
 return cue

# Runtime loads the finished original short recordings. Never synthesize a
# wave during a real battle frame. WAV bytes remain useful in the private PCK;
# ordinary Godot imports use the typed AudioStreamWAV resource.
func stream(id:String,event:String)->AudioStreamWAV:
 if not supports(id,event):return null
 var key=id+":"+event
 if library.has(key):
  order.erase(key);order.append(key);return library[key]
 var path="res://assets/sfx/regional/"+id+"-"+event+".wav"
 var cue:AudioStreamWAV
 if FileAccess.file_exists(path):cue=AudioStreamWAV.load_from_file(path)
 elif ResourceLoader.exists(path):cue=load(path) as AudioStreamWAV
 if cue==null:return null
 while order.size()>=LIMIT:library.erase(order.pop_front())
 library[key]=cue;order.append(key);return cue
