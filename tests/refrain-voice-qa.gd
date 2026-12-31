extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://legacy-late-case.json"),"authentic earned Refrain and party")
 var idx=s.g.party.find_custom(func(p):return p.id=="AWE-082")
 ck(idx>=0 and s.set_field_lead(idx),"native Refrain field lead")
 s.set_ecology_enabled(false);app.start_case();app.reduced_scene_motion=true;app.audio_suspended=false;app.set_effects_volume(-8);await process_frame
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/vox-vocal-manifest.json"))
 var rows=manifest.records.filter(func(r):return r.species=="AWE-082")
 ck(rows.size()==12,"12 source-derived Refrain vocal effects")
 for row in rows:
  var path="res://assets/sfx/vox/"+row.runtime_file
  var clip=load(path) as AudioStreamOggVorbis
  ck(clip!=null and not clip.loop and clip.get_length()>.1 and clip.get_length()<1.2 and FileAccess.get_sha256(path)==row.runtime_sha256,"exact actual native one-shot "+row.event)
  app.entity_voice.stop()
  ck(app.play_entity_voice("AWE-082",row.event) and app.entity_voice.stream.resource_path==path,"admitted Refrain sound "+row.event)
 app.entity_voice.stop()
 var before=s.g.duplicate(true)
 var score=app.music.stream
 app.partner_action();await process_frame
 ck(app.entity_voice.get_meta("specimen","")=="AWE-082" and app.entity_voice.get_meta("event","")=="observe","actual field check-in plays Refrain response")
 ck(s.g==before and app.music.stream==score,"field voice leaves gameplay and score intact")
 ck(app.voice_technique_event("Late Arrival")=="signature" and app.voice_technique_event("Unfinished Sentence")=="signature","canonical Refrain signature routing")
 ck(not app.play_entity_voice("AWE-081","observe"),"no invented Echolet sound alias")
 app.set_effects_volume(-60);ck(not app.play_entity_voice("AWE-082","encounter") and not app.entity_voice.playing,"muted effects remain silent")
 app.set_effects_volume(-8)
 var moves=s.equipped_techniques(s.g.party[0])
 ck(s.equip_technique(0,false,"Late Arrival","", "user://refrain-voice-equipped.json").ok or s.equipped_techniques(s.g.party[0]).has("Late Arrival"),"actual learned signature equipped")
 ck(s.begin_battle("AWE-081","wild","Broadcast Interference",false,12),"controlled native current-level ordinary fight")
 app.start_case();await process_frame
 var pp=int(s.g.party[0].pp.get("Late Arrival",s.data.moves["Late Arrival"].pp))
 await app.battle_use("move","Late Arrival",0)
 ck(int(s.g.party[0].pp.get("Late Arrival",0))==pp-1,"actual committed signature expenditure")
 ck(app.entity_voice.get_meta("specimen","")=="AWE-082" and app.entity_voice.stream.resource_path.contains("AWE-082-"),"committed combat uses authentic Refrain voice")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("REFRAIN VOICE ",checks," checks / ",failures," failures");quit(1 if failures else 0)
