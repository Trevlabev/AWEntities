extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,t:String):
 checks+=1
 if ok: print("PASS ",t)
 else: fails+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func send(n:Control,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func move(n:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=n.get_global_transform_with_canvas()*p;e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true);await process_frame
func key(n:Control,name:String):
 var e=InputEventAction.new();e.action=name;e.pressed=true;n._gui_input(e);await process_frame
func run():
 var overlay=OS.get_environment("AWE_REFUGE_OVERLAY")
 if not overlay.is_empty():ck(ProjectSettings.load_resource_pack(overlay,true),"load exact candidate source overlay")
 var s=S.new();ck(s.load_case("user://094-hall-unrevealed.json"),"load earned motel hall fixture")
 ck(s.g.map=="hall" and s.g.antechamber=="unseen","original unresolved room")
 look(s,"broadcastClue")
 ck(door(s,"guest12"),"walk into Room 12 via native doorway")
 ck(not s.open_antechamber("share"),"reject opening without evidence")
 var meal=look(s,"story-guest-twelve-meal")
 ck(not meal.is_empty(),"inspect the real meal")
 var r=look(s,"story-guest-twelve-bird")
 ck(r.get("kind","")=="antechamberChoice","bird offers authorized relationship")
 if r.get("kind","")!="antechamberChoice":quit(1);return
 ck(s.save_case("user://190-refuge-before.json"),"persist real earned fixture")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.reduced_scene_motion=true;m.start_case();await process_frame
 var initial=s.g.duplicate(true)
 m.handle(r);await process_frame
 var n=m.layer.get_node_or_null("PhysicalRefuge")
 ck(n!=null and n.ready_model,"actual scene instantiates 3D full-scale refuge")
 if n==null or not n.ready_model:quit(1);return
 for i in range(4):
  var p=n.point(i)
  ck(Rect2(Vector2.ZERO,n.size).has_point(p),"part inside viewport "+str(i))
 print("NATIVE POINTS ",[n.point(0),n.point(1),n.point(2),n.point(3)])
 for i in range(3):
  await send(n,n.point(i),true);await send(n,n.point(i),false)
  ck(s.g==initial and not n.active,"observe without touching belongings "+str(i))
 var p=n.point(3)
 await send(n,p,true);await send(n,p,false);ck(s.g==initial and not n.active and n.progress==0,"mere click does not complete binding")
 await send(n,p,true);await move(n,p+Vector2(-12,8));await send(n,p+Vector2(-12,8),false)
 ck(s.g==initial and n.progress==0,"short pull restores door without state change")
 await send(n,p,true);await move(n,p+Vector2(-34,25));await key(n,"ui_cancel");await send(n,p,false)
 ck(s.g==initial and n.progress==0,"cancel mid-pull restores door")
 n.selected=3;await key(n,"ui_accept");await key(n,"ui_right");ck(s.g==initial and n.active,"keyboard pull not committed until release")
 await key(n,"ui_cancel");ck(s.g==initial and not n.active,"keyboard cancel no native mutation")
 p=n.point(3)
 await send(n,p,true);await move(n,p+Vector2(-65,15));ck(s.g==initial and n.progress>=.66,"genuine hinge follows pointer; native untouched")
 await send(n,p+Vector2(-65,15),false);await process_frame
 ck(s.g.antechamber=="open","full pull commits original native refuge")
 var direct=S.new();direct.g=initial.duplicate(true)
 ck(direct.open_antechamber("share"),"native canonical comparator admits same earned state")
 ck(s.g==direct.g,"exact equivalent native state, including original logged testimony")
 var reload=S.new();ck(reload.load_case() and reload.g.antechamber=="open","native saved room persists")
 ck(not s.open_antechamber("share"),"cannot double grant")
 var memory=look(s,"guest12-memory");ck(not memory.is_empty() and s.g.antechamber=="filed","actual new threshold yields original authored evidence")
 print("REFUGE_190 ",checks-fails,"/",checks);quit(1 if fails else 0)
