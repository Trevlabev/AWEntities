extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,t:String):
 checks+=1
 if ok:print("PASS ",t)
 else:fails+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=false
 for mode in ["clock","register","radio"]:
  var s=S.new()
  ck(s.load_case("user://189-coh-par-"+mode+"-before.json"),"earned actual site "+mode)
  app.state=s;app.start_case();await process_frame
  var def=s.coherence.puzzles.filter(func(d):return d.id=="coh-par-"+mode)[0]
  var offers=s.coherence_offers(def.point).filter(func(d):return d.id==def.id)
  ck(offers.size()==1,"native admission "+mode)
  if offers.is_empty():quit(1);return
  app.open_coherence_offer(def.point,offers[0]);await process_frame
  var n=app.layer.get_node_or_null("LiveParadoxInstrument")
  ck(n!=null and n.ready_model and not n.low_motion,"actual normal-motion instrument "+mode)
  if n==null:quit(1);return
  var name="PX_Action"+str(int(def.solution[0]))
  var node=n.nodes[name] as Node3D
  var origin=node.global_position
  var basis=node.basis
  var p=n.part_point(name);var q=n.slot_point() if n._is_drag(name) else p+Vector2(0,18) if n._is_axis(name) else p
  await drag(n,p,q)
  ck(n.state.log.size()==1,"gesture records native action")
  if n._is_axis(name):
   ck(not node.basis.is_equal_approx(basis),"physical lever retains its turned orientation")
  else:
   ck(not node.global_position.is_equal_approx(origin),"physical component actually moves during feedback")
   await create_timer(.36).timeout
   ck(node.global_position.is_equal_approx(origin),"physical component recovers after tween")
  var before=s.g.duplicate(true)
  await drag(n,n.part_point("PX_Reset"),n.part_point("PX_Reset"))
  ck(n.state.log.is_empty() and s.g==before and node.global_position.is_equal_approx(origin) and node.basis.is_equal_approx(basis),"normal motion reset preserves native history")
  app.close_panel();await process_frame
 print("PARADOX MOTION ",checks-fails,"/",checks);quit(int(fails>0))
