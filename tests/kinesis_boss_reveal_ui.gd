extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name):
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var folder=OS.get_environment("HABITAT_FIXTURES")
 if folder.is_empty():folder="/tmp/awe-p6/data/godot/app_userdata/AWEntities- IRREGULAR"
 for row in [["return-carrier-field","channel_zero","boss"],["return-tribunal-guardian","phantaxis","astral_guardian"],["return-platform-prepared","broadcastor","dark_guardian"]]:
  var s=State.new()
  ck(s.load_case(folder+"/"+row[0]+".json"),"genuine connected case "+row[1])
  m.state=s;m.start_case();await process_frame;m.text_speed="Instant";m.reduced_scene_motion=false
  var r=s.start_carrier_combat() if row[2]=="boss" else s.start_tribunal_battle() if row[2]=="astral_guardian" else s.resolve_dark("confront")
  ck(r.get("kind")=="battle" and s.g.battle.kind==row[2],"actual story-authorized boss commitment "+row[1])
  var before=s.g.battle.duplicate(true)
  m.handle(r);await process_frame
  for i in range(14):
   if is_instance_valid(m.boss_reveal):break
   if not m.page_queue.is_empty() or m.panel_done.is_valid():m.advance_page()
   else:break
   await process_frame
  if DisplayServer.get_name()=="headless":
   ck(not is_instance_valid(m.boss_reveal) and is_instance_valid(m.battle_layer),"headless presentation fallback")
  else:
   ck(is_instance_valid(m.boss_reveal) and is_instance_valid(m.boss_video),"actual cinematic node "+row[1])
   if not is_instance_valid(m.boss_reveal):quit(1);return
   await create_timer(1.8).timeout
   ck(m.boss_video.is_playing() and m.boss_video.stream_position>.5,"video advances through actual decoded timeline "+row[1])
   ck(m.music_key==row[1]+"_reveal" and m.music.playing,"exact matching reveal cue "+row[1])
   await capture(row[1]+"-cinematic")
   if row[2]=="astral_guardian":
    for i in range(100):
     if not is_instance_valid(m.boss_reveal):break
     await create_timer(.15).timeout
    ck(not is_instance_valid(m.boss_reveal),"natural full cinematic completion")
   else:
    m.boss_reveal.get_node("SkipBossReveal").pressed.emit();await process_frame
    ck(not is_instance_valid(m.boss_reveal),"actual accessible Skip transition")
  await create_timer(.55).timeout
  ck(m.music_key==row[1]+"_battle" and m.music.playing,"actual matching battle music "+row[1])
  ck(s.g.battle==before and is_instance_valid(m.battle_layer),"animation cannot change canonical battle "+row[1])
  await capture(row[1]+"-actual-battle")
  ck(s.save_case("user://kinesis-"+row[1]+".json"),"persist active boss commitment")
  var restored=State.new();ck(restored.load_case("user://kinesis-"+row[1]+".json"),"restore exact active encounter")
  m.state=restored;m.start_case();await process_frame
  ck(not is_instance_valid(m.boss_reveal) and m.state.g.battle.kind==row[2],"restored battle never replays introduction")
  m.clear(m.battle_layer);m.battle_layer=null
  await process_frame
 print("KINESIS BOSS UI CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
