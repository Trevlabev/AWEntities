extends SceneTree
const F=preload("res://scripts/RegionalFoley.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func run():
 var f=F.new()
 var seen={}
 for id in F.IDS.keys():
  for event in F.EVENTS:
   var start=Time.get_ticks_usec()
   var offline=OS.has_environment("AWE_RENDER_FOLEY")
   var wav=f.render_master(id,event) if offline else f.stream(id,event)
   var generation_ms=float(Time.get_ticks_usec()-start)/1000.0
   ck(wav!=null and wav.mix_rate==22050 and wav.format==AudioStreamWAV.FORMAT_16_BITS and wav.loop_mode==AudioStreamWAV.LOOP_DISABLED and not wav.stereo,"finite original physical cue "+id+" "+event)
   var peak=0.0;var acc=0.0
   for i in range(0,wav.data.size(),2):
    var v=float(wav.data.decode_s16(i))/32767.0
    peak=maxf(peak,absf(v));acc+=v*v
   var rms=sqrt(acc/maxf(1.0,wav.data.size()/2.0))
   ck(peak>.045 and peak<=.70 and rms>.004 and rms<.38,"nonclipped non-silent PCM "+id+" "+event+" peak "+str(peak)+" rms "+str(rms)+" gen "+str(generation_ms)+"ms")
   var ctx=HashingContext.new();ctx.start(HashingContext.HASH_SHA256);ctx.update(wav.data);var code=ctx.finish().hex_encode();ck(not seen.has(code),"distinct waveform "+id+" "+event);seen[code]=true
   if not offline:ck(f.stream(id,event)==wav and f.order.size()<=F.LIMIT,"bounded event cache")
   if not OS.get_environment("AWE_QA_OUT").is_empty():ck(wav.save_to_wav(OS.get_environment("AWE_QA_OUT")+"/"+id+"-"+event+".wav")==OK,"editable master render saved")
 ck(f.stream("AWE-081","encounter")==null,"does not override original Echolet sound")
 ck(f.stream("AWE-089","encounter")==null,"does not override existing VOX")
 print("REGIONAL FOLEY ",n-fail,"/",n," failures ",fail);quit(fail!=0)
