extends SceneTree
const P=preload("res://scripts/MusicPolicy.gd")
var failures=0
var checks=0
func ck(ok:bool,desc:String):
 checks+=1
 if ok:print("PASS ",desc)
 else:failures+=1;push_error(desc)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://fabula-optional-complete.json"),"earned episode completion")
 var e=s.interference_postcredits("user://music-crisis-proof.json")
 ck(e.get("id","")=="INT-10" and s.interference_acknowledge("INT-10","user://music-crisis-proof.json"),"physical crisis and acknowledgement")
 ck(s.start_next_chapter("ordinary","user://music-crisis-proof.json").ok,"native Ordinary Hours opens")
 app.start_case();await process_frame
 print("WITNESS ", app.music_key," ",app.music.stream.resource_path," map=",s.g.map," context=",app.music_context," ordinary=",s.g.ordinaryHours.phase)
 ck(app.music_key=="rv_ordinary_hours" and app.music.stream is AudioStreamOggVorbis and app.music.stream.loop and absf(app.music.stream.get_length()-load("res://assets/music/rv_ordinary_hours.ogg").get_length())<0.001,"actual intended Ordinary Hours score after mandatory physical crisis")
 var f={"interferenceResidue":true,"interferenceAudioAvailable":true}
 ck(P.region("operations",f,true)=="rv_residual","residual score preserved outside active chapter")
 f.ordinaryPhase="collecting"
 ck(P.region("orientation",f,true)=="rv_occupational_hazards","orientation chapter score")
 ck(P.region("reception",f,true)=="rv_administrative","reception chapter score")
 f.ordinaryPhase="closed";f.alderPhase="surveying";f.alderConsent=true
 ck(P.region("alder_town",f,true)=="rv_leave_behind","Alder consent score remains audible")
 ck(P.region("alder_habitat",f,true)=="rv_underbrush","Alder field score remains audible")
 f.alderPhase="closed"
 ck(P.region("alder_town",f,true)=="rv_alder","resolved town receives its established return score")
 ck(P.region("alder_habitat",f,true)=="rv_residual","settled field can return to residual atmosphere")
 f.deadAirPhase="collecting"
 ck(P.region("switchback_village",f,true)=="rv_listening","active Dead Air field score")
 ck(P.region("relay_gorge",f,true)=="rv_stations","active relay score")
 f.deadAirPhase="closed"
 ck(P.region("relay_gorge",f,true)=="rv_residual","closed Dead Air residue still audible")
 ck(P.resolve(true,"operations",f,true,{"enemy":{"id":"AWE-010"},"kind":"wild","trainer":false})=="wild","battle priority unchanged")
 ck(P.resolve(true,"operations",f,true,null,"rv_hypothesis")=="rv_hypothesis","Vale finite cue priority unchanged")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("MUSIC CHAPTER RESIDUE ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
