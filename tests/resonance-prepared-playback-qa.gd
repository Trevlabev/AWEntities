extends SceneTree
# Qualify exact user-supplied game derivatives: bounded native decoding and EOF/loop behavior.
# This is not a musical audition, and does not write or reconstruct any audio.
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,desc:String):
 checks+=1
 if not ok:failures+=1;push_error(desc)
func energy(samples:PackedVector2Array)->float:
 var e=0.0
 for v in samples:
  if not is_finite(v.x) or not is_finite(v.y):return -1.0
  e+=v.length_squared()
 return e
func run():
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://data/soundtrack-manifest.json"))
 var count=0
 for row in rows:
  if row.status!="RUNTIME_PREPARED_PLAYBACK_TEST_PENDING" and row.get("nativePlaybackQualification",{}).get("revision","")!="0.134":continue
  var key=str(row.key);var path="res://assets/music/"+key+".ogg"
  ck(ResourceLoader.exists(path),key+" available")
  if not ResourceLoader.exists(path):continue
  var original=load(path)
  ck(original is AudioStreamOggVorbis and FileAccess.get_sha256(path)==row.sha256,key+" approved exact Vorbis derivative")
  var d=original.get_length();var loop=bool(row.loop.enabled);var offset=float(row.loop.get("startSec",0.0))
  ck(d>1 and (not loop or absf(d-float(row.loop.endSec))<.05) and offset<d,key+" duration and loop endpoint")
  var stream=original.duplicate();stream.loop=loop;stream.loop_offset=offset
  var pb=stream.instantiate_playback();pb.start(d*.35)
  var middle=pb.mix_audio(1.0,24000)
  ck(middle.size()==24000 and energy(middle)>0,key+" native mid-track playback, finite nonsilent samples")
  pb.stop();pb.start(d-.12)
  var end_samples=pb.mix_audio(1.0,24000)
  var tail=pb.get_playback_position()
  ck(energy(end_samples)>=0 and end_samples.size()>0,key+" finite native endpoint samples")
  if loop:
   ck(pb.get_loop_count()==1 and pb.is_playing() and absf(tail-offset)<1.1,key+" native loop returns to declared offset")
  else:
   ck(not pb.is_playing() and pb.get_loop_count()==0,key+" correct finite cue termination")
  pb.stop();count+=1
  print("PLAYBACK ",key," duration=",d," loop=",loop," endpoint=",tail," sampledRMS=",sqrt(energy(middle)/maxi(1,middle.size()*2)))
 ck(count==39,"all 39 exact pending derivatives covered")
 print("PREPARED AUDIO ",count," tracks / ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
