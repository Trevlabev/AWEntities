extends SceneTree
var count=0
var fail=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func click(n:Control,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func move(n:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=n.get_global_transform_with_canvas()*p;e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true);await process_frame
func drag(n:Control,p:Vector2,z:Vector2):
 await click(n,p,true);await move(n,z);await click(n,z,false);await process_frame;await process_frame
func near(s:RefCounted,id:String)->bool:
 for t in s.field_points():
  if t.id!=id:continue
  for d in s.route(Vector2i(t.x,t.y)).get("steps",[]):
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 ck(OS.get_environment("AWE_RITUAL_OVERLAY").is_empty() or ProjectSettings.load_resource_pack(OS.get_environment("AWE_RITUAL_OVERLAY"),true),"exact candidate overlay")
 var S=load("res://scripts/State.gd");var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.reduced_scene_motion=true
 var s=S.new();ck(s.load_case("user://return-heart-exit.json"),"earned recovered Switch on Heart")
 ck(s.return_from_heart().ok and s.g.map=="lab","actual doorway return")
 ck(near(s,"return-switch"),"walk to examination bench")
 ck(s.interact("return-switch").kind=="liminalAstralReturn","mandatory debrief")
 ck(s.acknowledge_liminal("astral_return"),"acknowledge debrief")
 m.state=s;m.start_case();await process_frame;m.cancel_cast_intro();m.load_map()
 for r in [["test","examined"],["socket","socketed"]]:
  m.close_panel();await process_frame
  var offer:Dictionary=s.interact("return-switch");ck(offer.get("stage","")==r[0],"actual native "+str(r[0])+" offer")
  m.show_return_switch(offer);await process_frame;await process_frame
  var n=m.layer.get_node_or_null("LiveReturnExamination")
  ck(n!=null and n.ready_model,"physical "+str(r[0])+" surface")
  if n==null:continue
  var before=s.g.duplicate(true)
  if r[0]=="test":
   await drag(n,n.point_for(10),n.point_for(10));ck(s.g==before,"independent lamp alone does not advance")
   var p=n.point_for(4);var z=n.drag_target(4)
   await drag(n,p,p);ck(s.g==before,"short toggle draft no commit")
   await drag(n,p+Vector2(2,1),z+Vector2(2,1));ck(s.g==before and n.toggle_tested,"lever motion alone remains local")
   await drag(n,n.point_for(10),n.point_for(10));await process_frame
  else:
   var p=n.point_for(9);var z=n.drag_target(9)
   await drag(n,p,p);ck(s.g==before,"short switch placement no commit")
   await drag(n,p,z);ck(s.g==before and n.switch_seated,"seating alone remains local")
   await drag(n,n.point_for(0),n.drag_target(0));await process_frame
  ck(s.g.returnSpine.artifact==r[1],"native "+str(r[1])+" receipt")
 m.close_panel();await process_frame
 var b=S.new();ck(b.load_case("user://binding-quality-return-switch.json"),"actual prior native binding receipt")
 m.state=b;m.start_case();await process_frame;m.cancel_cast_intro();m.load_map()
 ck(near(b,"return-switch"),"return to prepared interface")
 var offer=b.interact("return-switch");ck(offer.get("stage","")=="prepare","actual native tether offer")
 m.show_return_switch(offer);await process_frame;await process_frame
 var n=m.layer.get_node_or_null("LiveReturnExamination");ck(n!=null and n.ready_model,"modeled prepare")
 if n!=null:
  var prior=b.g.duplicate(true)
  await drag(n,n.point_for(10),n.point_for(10));ck(b.g==prior,"lamp alone cannot prepare")
  await drag(n,n.point_for(5),n.point_for(5));ck(b.g==prior and n.optical_tested,"optical read requires lamp corroboration")
  await drag(n,n.point_for(10),n.point_for(10));await process_frame
  ck(b.g.returnSpine.artifact=="ready","actual native independent tether ready")
  ck(b.save_case("user://quality-switch-ready.json"),"prepared save")
  var reload=S.new();ck(reload.load_case("user://quality-switch-ready.json") and reload.g.returnSpine.artifact=="ready","prepared reload")
 print("RETURN EXAMINATION RESULT ",count," FAILURES ",fail)
 quit(1 if fail else 0)
