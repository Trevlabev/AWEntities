extends SceneTree
var checks=0
var failures=0
func ck(v:bool,txt:String):
 checks+=1
 if v:print("PASS ",txt)
 else:failures+=1;printerr("FAIL ",txt)
func _initialize():call_deferred("run")
func pause(t=.12):await create_timer(t).timeout
func button(w,p:Vector2,pressed:bool):
 var e=InputEventMouseButton.new();e.position=p;e.button_index=MOUSE_BUTTON_LEFT;e.pressed=pressed;w._gui_input(e)
func move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func drag(w,part:int,end:Vector2):
 var start=w.point_for(part);button(w,start,true);move(w,start.lerp(end,.5));move(w,end);button(w,end,false)
func tap(w,part:int):
 var p=w.point_for(part);button(w,p,true);button(w,p,false)
func key(w,name:String):
 var e=InputEventAction.new();e.action=name;e.pressed=true;w._gui_input(e)
func surface(app):return app.layer.get_node_or_null("LivePhantaxisOptics") if is_instance_valid(app.layer) else null
func records(app):return app.layer.get_node_or_null("PhysicalGuardianRecords") if is_instance_valid(app.layer) else null
func no_menu(app):return app.layer.get_node_or_null("AstralPuzzleChoice0")==null and app.layer.get_node_or_null("AstralPuzzleChoice1")==null and app.layer.get_node_or_null("PhantaxisReadingConfirm")==null
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await pause(.3)
 var s=app.state
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  ck(s.load_case("user://return-tribunal-guardian-"+starter+".json"),"earned actual guardian case "+starter)
  app.reduced_scene_motion=true;app.start_case();await pause(.2)
  app.show_astral_puzzle("guardian");await pause(.18)
  var w=surface(app);ck(w!=null and w.ready_model and no_menu(app),"live articulated 3D optical witness; no legacy answer cards")
  if w==null or not w.ready_model:quit(1);return
  var before=s.g.duplicate(true)
  tap(w,1);await pause();ck(s.g==before,"center position cannot submit a witness")
  w=surface(app);drag(w,0,w.detent_point(-1));await pause(.1)
  ck(w.detent==-1 and w.echo_offset()!=Vector3.ZERO and s.g==before,"moving lens displaces reflected image, native state not committed")
  tap(w,1);await pause(.2);ck(s.g==before,"force reflection rejected without changing guardian evidence")
  w=surface(app);w.selected=0;key(w,"ui_accept");key(w,"ui_right");key(w,"ui_cancel")
  ck(w.detent==-1 and s.g==before,"cancel restores lens and preserves evidence")
  drag(w,0,w.detent_point(1));await pause(.1)
  ck(w.detent==1 and w.echo_offset()!=Vector3.ZERO and s.g==before,"independent actual position remains separate before recording")
  tap(w,1);await pause(.2);ck(s.g.astralTopology.guardian_steps==["reflection"] and s.g.liminalChapter.guardian==null,"first independent optical reading commits native reflection receipt only")
  var bench=records(app);ck(bench!=null and bench.ready_model and no_menu(app),"second stage uses actual tablet geometry, not menu")
  if bench==null:quit(1);return
  var partial=s.g.duplicate(true)
  drag(bench,0,bench.target_for(0));await pause(.08);tap(bench,2);await pause(.18)
  ck(s.g==partial,"one seated record cannot collapse guardian")
  bench=records(app);ck(bench!=null and bench.drafts[0]>.9,"wrong second-stage test retains draft for further observation")
  if bench==null:quit(1);return
  drag(bench,1,bench.target_for(1));await pause(.08)
  ck(bench.drafts==[1.0,1.0] and s.g==partial,"both independent position markers retained; no premature state change")
  tap(bench,2);await pause(.4)
  ck(s.g.liminalChapter.guardian=="stabilize" and s.g.astralTopology.guardian_steps==["reflection","relation"],"peaceful guardian resolution through physical evidence "+starter)
  ck(s.g.astralTopology.tribunal=="both" and not s.point_available("tribunal-guardian"),"both original position records retained and guardian withdraws")
  var path="user://184-guardian-"+starter+".json";ck(s.save_case(path) and s.load_case(path) and s.g.liminalChapter.guardian=="stabilize","same existing save schema and resolution")
 print("PHYSICAL PHANTAXIS ",checks-failures,"/",checks);quit(int(failures>0))
