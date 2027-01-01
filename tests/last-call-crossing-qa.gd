extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,t:String):
 checks+=1
 if ok:print("PASS ",t)
 else:fails+=1;printerr("FAIL ",t)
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
 if not overlay.is_empty():ck(ProjectSettings.load_resource_pack(overlay,true),"load private candidate overlay")
 var s=S.new();ck(s.load_case("user://094-hall-unrevealed.json"),"earned deployed field partner")
 s.set_ecology_enabled(false)
 for map in ["motel","road","clearing","relay"]:ck(door(s,map),"walk existing world to "+map)
 var contact=look(s,"lastcall-merrin");ck(not contact.is_empty() and s.g.lastCall.accepted,"actual Merrin contact")
 ck(door(s,"listening_gorge"),"native admitted gorge doorway")
 ck(not s.choose_last_call_route("ground").get("ok",false),"route denied without evidence")
 ck(not look(s,"lastcall-wire").is_empty() and s.g.lastCall.wire,"observe actual severed wire")
 ck(not look(s,"lastcall-log").is_empty() and s.g.lastCall.log,"observe actual watch log")
 ck(s.save_case("user://190-lastcall-evidence.json"),"earned data before two distinct routes")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for mode in ["ground","echo"]:
  ck(s.load_case("user://190-lastcall-evidence.json"),"independent actual evidence case "+mode)
  var r=look(s,"lastcall-"+mode);ck(r.get("kind","")=="lastCallRoute" and str(r.mode)==mode,"native site offer "+mode)
  if r.get("kind","")!="lastCallRoute":quit(1);return
  ck(s.save_case("user://190-lastcall-"+mode+"-before.json"),"earned "+mode+" site fixture")
  m.state=s;m.reduced_scene_motion=true;m.start_case();await process_frame
  var initial=s.g.duplicate(true);m.handle(r);await process_frame
  var n=m.layer.get_node_or_null("PhysicalLastCall")
  ck(n!=null and n.ready_model,"genuine articulated 3D route instrument "+mode)
  if n==null or not n.ready_model:quit(1);return
  var p=n.part_point();var z=n.target()
  print("POINTS ",mode,p,z)
  ck(Rect2(Vector2.ZERO,n.size).has_point(p) and Rect2(Vector2.ZERO,n.size).has_point(z),"interactive parts in view")
  await send(n,p,true);await send(n,p,false);ck(s.g==initial and n.progress==0,"click alone does not set route")
  await send(n,p,true);await move(n,p+Vector2(6,8));await send(n,p+Vector2(6,8),false);ck(s.g==initial and n.progress==0,"small gesture no commit")
  await key(n,"ui_accept");await key(n,"ui_right");await key(n,"ui_cancel");ck(s.g==initial and n.progress==0,"keyboard cancels")
  p=n.part_point()
  z=n.target() if mode=="ground" else p+Vector2(65,0)
  await send(n,p,true);await move(n,z)
  ck(n.progress>=.77 and s.g==initial,"completed physical movement before native receipt")
  await send(n,z,false);await process_frame
  ck(s.g.lastCall.route==mode,"actual native route selected "+mode)
  var direct=S.new();direct.g=initial.duplicate(true)
  ck(direct.choose_last_call_route(mode).ok and s.g==direct.g,"exact original state and narrative log")
  var reload=S.new();ck(reload.load_case() and reload.g.lastCall.route==mode,"route persists")
  ck(not s.choose_last_call_route("ground" if mode=="echo" else "echo").get("ok",false),"cannot change committed branch")
  var cells=S.LastCall.route_cells(s.g.lastCall)
  ck(cells.size()==3 and cells.all(func(pos):return s.valid_cell(pos,s.map_data())),"native route becomes traversable")
  ck(door(s,"listening_vault"),"walk selected actual crossing to original vault")
  m.close_panel()
 print("LAST_CALL_190 ",checks-fails,"/",checks);quit(1 if fails else 0)
