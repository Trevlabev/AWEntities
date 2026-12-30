extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var service=m.coherence_presentation
 ck(service.effects.size()==30 and service.sounds.size()==40 and service.beds.size()==8,"exact source visual and audio inventory")
 for affinity in ["Memetic","Patterned","Astral","Darkness","Light","Art","Telekinetic","Mold","Threshold","Temporal","Altered","Entropy","Dream","Paranatural","Paradox"]:
  for cue in ["charge","impact"]:
   var node=service.effect(affinity,cue,Vector2(80,80),76,false)
   ck(node!=null and node.texture is AtlasTexture,"actual loaded texture "+affinity+" "+cue)
   if node:
    root.add_child(node);node.set_process(false);var start=node.texture.region;node.seek(.5)
    ck(node.texture.region!=start,"real animated frame "+affinity+" "+cue);node.queue_free()
   var static_fx=service.effect(affinity,cue,Vector2(80,80),76,true)
   ck(static_fx!=null,"accessible still "+affinity+" "+cue)
   if static_fx:
    var start=static_fx.texture.region;static_fx.seek(.8);ck(static_fx.texture.region==start,"reduced motion still "+affinity+" "+cue);static_fx.free()
   ck(service.sound(affinity+":"+cue) is AudioStreamWAV,"actual affinity feedback "+affinity+" "+cue)
 for key in ["file_open","file_confirm","file_reject","hotspot","alignment","specimen_accept","specimen_rest","door_shift","anomaly_near","anomaly_resolve"]:
  ck(service.sound(key) is AudioStreamWAV,"actual interaction cue "+key)
 var state=State.new();state.choose("AWE-004");m.state=state;m.start_case();await process_frame
 m.reduced_scene_motion=false
 for row in [["reception","bureau_ventilation"],["office","motel_electrical_room"],["reservoir","county_wind"],["relay","relay_interference"],["astral_archive","astral_air"],["dark_station","dark_station_air"],["interstice","interstice_habitat"],["archive","archive_roomtone"]]:
  state.visit(row[0]);state.g.x=3;state.g.y=4
  m.refresh_ambience()
  ck(m.ambience_key=="coherence:"+row[1] and m.ambience.stream is AudioStreamOggVorbis and m.ambience.stream.loop,"actual regional audio "+row[0])
  var stream=m.ambience.stream;m.refresh_ambience();ck(m.ambience.stream==stream,"same region does not restart "+row[0])
 state=State.new();ck(state.load_case("user://four-affinity-battle-AWE-049.json"),"actual native battle fixture")
 m.state=state;m.start_case();m.show_battle();await process_frame
 ck(m.ambience_key=="" and not m.ambience.playing,"battle suppresses environment bed")
 ck(m.ally_view.get_meta("KinesisAction","")=="idle","restored battle skips new spawn sequence")
 var saved=state.portable_record()
 # Fresh battle admission fixture is separate from restored encounter.
 m.incarnation_spawn_pending=true;m.show_battle();await process_frame
 ck(m.battle_animating and m.ally_view.get_meta("KinesisAction","")=="manifestation","admitted manifestation cue locks action")
 await create_timer(.8).timeout
 ck(not m.battle_animating and state.portable_record()==saved,"spawn completes with no mechanics mutation")
 var actor=m.ally_view
 m.battle_animating=true
 m.actor_gesture(actor,"strike",1.0);await create_timer(.10).timeout
 ck(actor.get_meta("KinesisAction","")=="anticipation","new anticipation actually used")
 await create_timer(.32).timeout
 ck(actor.get_meta("KinesisAction","")=="attack","new authored attack actually used")
 await create_timer(.25).timeout
 ck(actor.get_meta("KinesisAction","")=="recovery","new recovery actually used")
 await create_timer(.25).timeout;m.battle_animating=false
 ck(actor.get_meta("KinesisAction","")=="idle" and state.portable_record()==saved,"gesture restores idle and never commits")
 var technique="Recursive Strike"
 ck(state.move_details(technique).allowed and state.move_details(technique).type=="Patterned","actual equipped Patterned action in earned fixture")
 m.battle_use("move",technique);await create_timer(.05).timeout
 ck(m.battle_animating and m.battle_effects.find_children("CoherenceAffinityEffect","TextureRect",true,false).size()==1,"actual committed action uses charge visualization")
 ck(m.action_audio.stream!=null and m.action_audio.stream.resource_path.ends_with("patterned_charge.wav"),"actual committed technique sound")
 var committed=state.portable_record();m.battle_use("move",technique)
 ck(state.portable_record()==committed,"duplicate input blocked")
 for tick in range(150):
  if not m.battle_animating:break
  await create_timer(.05).timeout
 ck(not m.battle_animating and state.portable_record()!=saved,"native action finishes exactly once")
 m.set_effects_volume(-60);var stream=m.action_audio.stream;m.play_coherence_sound("Patterned:charge");ck(m.action_audio.stream==stream and m.action_audio.volume_db<=-60,"mute prevents new presentation sound")
 m.set_effects_volume(-11)
 for row in [["AWE-064","boss"],["AWE-110","astral_guardian"],["AWE-039","dark_guardian"]]:
  var s=State.new();s.choose("AWE-004");s.begin_battle(row[0],row[1],"Standard Environment",false);s.shift_boss_phase(s.g.battle,true)
  var snapshot=s.portable_record();var intent=s.enemy_intent();var info=service.telegraph(s.g.battle,intent)
  ck(not info.is_empty() and info.kind==intent.kind and info.caption==intent.caption,"exact phase-two intent "+row[0])
  ck(s.portable_record()==snapshot,"telegraph is read-only "+row[0])
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("INCARNATION COHERENCE UI ",checks," checks ",fails," failures")
 quit(0 if fails==0 else 1)
