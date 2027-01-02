extends SceneTree
var checks=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func create_app(file:String):
 var S=load("res://scripts/State.gd");var s=S.new();ck(s.load_case("user://"+file),"load genuinely earned "+file)
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.reduced_scene_motion=true;a.state=s;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func dispose(a):
 a.queue_free();await process_frame;await process_frame
func mouse(t,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;t._gui_input(e)
func move(t,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;t._gui_input(e)
func clip(a,t,name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 if im!=null and not im.is_empty():im.save_png(OS.get_environment("AWE_QA_OUT")+"/"+name+".png")
func drag(t,p:Vector2,q:Vector2):
 mouse(t,p,true);move(t,q);mouse(t,q,false)
func saved_has(observation:String)->bool:
 var s=load("res://scripts/State.gd").new();return s.load_case("user://native-case-v1.json") and s.g.observations.has(observation)
func run():
 var a=await create_app("194-clock-AWE-004.json")
 a.interact_world("story-punchclock");await process_frame
 var t=a.layer.get_node_or_null("PhysicalReceptionClock")
 ck(t!=null and t.ready_model,"actual reception field interaction presents 3D clock")
 if t!=null:
  var p=t.point(1)+Vector2(6,3);var q=t.target()+Vector2(6,3);mouse(t,p,true);move(t,q);await clip(a,t,"01-actual-clock");mouse(t,q,false)
  ck(a.state.reception_clock_stage()!="unseen","physical card receipt filed on real State")
  var s=load("res://scripts/State.gd").new();ck(s.load_case("user://native-case-v1.json") and s.reception_clock_stage()==a.state.reception_clock_stage(),"actual clock receipt persists")
 await dispose(a)
 a=await create_app("194-refuge-AWE-004.json");a.interact_world("story-guest-twelve-bird");await process_frame
 t=a.layer.get_node_or_null("PhysicalRefuge")
 ck(t!=null and t.ready_model,"actual Room 12 field interaction opens physical refuge")
 if t!=null:
  var p=t.point(3);mouse(t,p,true);move(t,p-Vector2(48,0));await clip(a,t,"02-actual-refuge");mouse(t,p-Vector2(48,0),false)
  ck(a.state.g.antechamber=="open","actual door opens native alcove")
  var s=load("res://scripts/State.gd").new();ck(s.load_case("user://native-case-v1.json") and s.g.antechamber=="open","refuge native commitment survives reload")
 await dispose(a)
 a=await create_app("return-before-fold.json");a.interact_world("astral-fold-console");await process_frame
 t=a.layer.get_node_or_null("LiveAstralFold")
 ck(t!=null and t.ready_model,"actual Astral console opens original articulated fold")
 if t!=null:
  var before=a.state.g.duplicate(true);var p=t.mark_point(0,0);mouse(t,p,true);mouse(t,p,false)
  ck(a.state.g==before and t.draft==[2,0],"ordinary edge click leaves state and draft untouched")
  drag(t,t.mark_point(0,2),t.mark_point(0,0));drag(t,t.mark_point(1,0),t.mark_point(1,2))
  await clip(a,t,"03-actual-fold")
  var v=t.point_for(2);mouse(t,v,true);mouse(t,v,false)
  ck(a.state.g.traversal.has("astral-fold") and a.state.valid_cell(Vector2i(9,5),a.state.map_data()),"actual verification reveals native walkable bridge")
  var s=load("res://scripts/State.gd").new();ck(s.load_case("user://native-case-v1.json") and s.g.traversal.has("astral-fold"),"native bridge receipt persists")
 await dispose(a)
 a=await create_app("return-signal-before.json")
 a.interact_world("signal-patchboard");await process_frame
 t=a.layer.get_node_or_null("LiveCircuitWorkbench")
 ck(t!=null and t.ready_model,"actual Signal House field interaction opens circuits")
 if t!=null:
  var p=t.point_for(0)+Vector2(0,9);mouse(t,p,true);mouse(t,p,false)
  ck(a.state.g.darkTopology.circuit.is_empty() and t.value<.01,"off-center click never isolates native circuit")
  mouse(t,p,true);move(t,p+Vector2(0,35));await clip(a,t,"04-actual-signal");mouse(t,p+Vector2(0,35),false);await process_frame
  ck(a.state.g.darkTopology.circuit==["isolate"],"actual horn-only lever commits native first witness")
  var stage=a.layer.get_node_or_null("LiveCircuitWorkbench")
  ck(stage!=null and stage.phase==1,"second independent witness renders actual circuit")
  if stage!=null:
   var v=stage.point_for(2);mouse(stage,v,true);mouse(stage,v,false)
   ck(a.state.g.darkTopology.circuit==["isolate","verify"],"actual exit test commits second witness")
   var s=load("res://scripts/State.gd").new();ck(s.load_case("user://native-case-v1.json") and s.g.darkTopology.circuit==["isolate","verify"],"native circuit survives reload")
 await dispose(a)
 print("EARNED STORY UI ",checks," checks ",fail," failures");quit(1 if fail else 0)
