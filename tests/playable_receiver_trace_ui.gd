extends SceneTree
var failures=0
func check(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=true;m.start_case();m.state.choose("AWE-007");m.state.g.flags.deployed=true;m.state.visit("road");m.state.g.x=3;m.state.g.y=7;m.load_map();await process_frame
 m.handle(m.state.interact("rhea-field"));m.close_panel()
 m.state.g.x=26;m.state.g.y=6;m.load_map();await process_frame
 check(m.world.get_node_or_null("ReceiverTraceField")!=null and m.observation_button.visible and m.observation_button.text=="Q · TRACE","existing touch control activates receiver without new modal")
 m.observation_button.pressed.emit();await process_frame
 check(not m.modal and m.state.receiver_trace_details().stage==1,"actual button reveals next ground mark")
 for target in [Vector2i(28,7),Vector2i(29,8)]:
  var route=m.state.route(target)
  for d in route.steps:
   m.do_step(d);await create_timer(.20).timeout
  check(m.state.position()==target and m.observation_button.visible and m.observation_button.text=="Q · TRACE","actual locomotion finds next ground mark")
  m.partner_action();await process_frame
  check(not m.modal,"investigation remains in world")
 check(m.state.receiver_trace_details().stage==3 and not m.state.g.rheaCase.found,"physical trace ends at original record")
 m.use_near();await process_frame
 check(m.modal and m.state.g.rheaCase.found,"E recovers original record")
 m.close_panel();check(not m.world.get_node("Objects/RheaFieldForm").visible,"original is removed from world")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame
 print("RECEIVER UI FAILURES ",failures);quit(1 if failures else 0)
