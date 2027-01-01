extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.set_effects_volume(-8)
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/vox-vocal-manifest.json"))
 for row in manifest.records:
  var p="res://assets/sfx/vox/"+row.runtime_file
  var clip=load(p) as AudioStreamOggVorbis
  ck(clip!=null and clip.get_length()>.1 and clip.get_length()<1.2,"actual import, bounded one-shot "+row.runtime_file)
 var state=State.new()
 var loaded=state.load_case("user://vox-field-AWE-099.json")
 ck(loaded,"actual earned roaming encounter record")
 if not loaded:quit(1);return
 a.state=state;a.start_case();a.reduced_scene_motion=true;await process_frame
 var point=state.habitat_point()
 ck(not point.is_empty() and point.entity=="AWE-099","specific wild encounter")
 a.show_field_reading(point.id);await process_frame
 var button=a.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="APPROACH")[0]
 button.pressed.emit();await create_timer(.1).timeout
 ck(state.g.battle!=null and state.g.battle.enemy.id=="AWE-099","real UI approaches")
 ck(a.entity_voice.stream!=null and a.entity_voice.stream.resource_path.ends_with("AWE-099-encounter.ogg"),"actual committed entrance plays species voice")
 ck(a.action_audio!=a.entity_voice and a.music!=a.entity_voice,"additive voice bus; previous score and effects intact")
 var prior=a.entity_voice.stream
 a.show_battle();await process_frame
 ck(a.entity_voice.stream==prior,"battle redraw does not restart/admit sound")
 a.set_effects_volume(-60)
 ck(not a.entity_voice.playing and not a.play_entity_voice("AWE-099","signature"),"FX mute immediately stops and prevents voice")
 a.set_effects_volume(-8)
 ck(not a.play_entity_voice("AWE-147","encounter"),"no unknown specimen fallback")
 ck(a.play_entity_voice("AWE-099","guard") and a.entity_voice.stream.resource_path.ends_with("AWE-099-guard.ogg"),"real mapped guard voice")
 ck(not a.play_entity_voice("AWE-099","guard") or not a.entity_voice.playing,"no same playing clip restart")
 a.set_pause_when_unfocused(true)
 a._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
 ck(a.entity_voice.stream_paused,"focus-out pauses voice")
 a._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
 ck(not a.entity_voice.stream_paused,"focus-in resumes voice")
 var chosen=State.new()
 ck(chosen.load_case("user://vox-observed.json"),"actual captured individual record")
 var index=chosen.g.party.find_custom(func(u):return u.id=="AWE-099")
 ck(chosen.set_field_lead(index),"actual partner selected")
 var current=chosen.equipped_techniques(chosen.g.party[0])
 if not current.has("Mimetic Pulse"):ck(chosen.equip_technique(0,false,"Mimetic Pulse",current[0],"user://vox-audio-technique.json").ok,"native technique equipped")
 ck(chosen.begin_battle("AWE-100","wild","Broadcast Interference",false,16),"controlled tactical UI encounter")
 a.state=chosen;a.start_case();await process_frame
 var before=int(chosen.g.party[0].pp.get("Mimetic Pulse",chosen.data.moves["Mimetic Pulse"].pp))
 await a.battle_use("move","Mimetic Pulse",0)
 ck(int(chosen.g.party[0].pp["Mimetic Pulse"])==before-1,"one authoritative move commitment")
 ck(a.entity_voice.get_meta("specimen","") in ["AWE-099","AWE-100"] and a.entity_voice.stream.resource_path.contains("/vox/"),"actual attack/impact voice driven by committed native action")
 ck(a.voice_technique_event("Borrowed Syllable")=="signature" and a.voice_technique_event("Harmonic Shelter")=="guard","proper signature and guard routes")
 var bind=State.new()
 ck(bind.load_case("user://vox-field-AWE-100.json"),"earned mature roaming record")
 a.state=bind;a.start_case();await process_frame
 var candidate=bind.habitat_point()
 ck(bind.interact(candidate.id).get("kind","")=="battle","actual mature encounter")
 a.show_committed_battle();await process_frame
 ck(a.entity_voice.stream.resource_path.ends_with("AWE-100-encounter.ogg"),"separate mature encounter voice")
 await a.battle_use("bind","Isolation",0.0)
 ck(bind.g.battle==null and bind.g.research["AWE-100"].bound,"actual native binding succeeded")
 ck(a.entity_voice.stream.resource_path.ends_with("AWE-100-bind_success.ogg"),"committed binding voice, not ordinary generic sound")
 a.entity_voice.stop();a.entity_voice.stream=null;prior=null
 a.queue_free();await process_frame;await process_frame
 print("VOX VOCAL FEEDBACK ",checks," checks / ",fails," failures")
 quit(int(fails>0))
