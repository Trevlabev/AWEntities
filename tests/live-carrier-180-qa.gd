extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func pause(t:float):await create_timer(t).timeout
func _initialize():call_deferred("run")
func drag(w,p:Vector2,q:Vector2):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=p;w._gui_input(e)
 var m=InputEventMouseMotion.new();m.position=q;w._gui_input(m)
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=q;w._gui_input(e)
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await pause(.3)
 app.reduced_scene_motion=true
 var s=app.state
 ck(s.load_case("user://return-carrier-field-AWE-001.json"),"earned room thirteen prepared intervention case")
 app.start_case();await pause(.3)
 ck(s.carrier_field_ready(),"both optional climax paths remain available")
 ck(s.interact("benediction").kind=="carrierFieldOffer","native encounter still offers prepared intervention")
 app.show_carrier_field();await pause(.3)
 for stage in range(3):
  var w=app.layer.get_node_or_null("PhysicalCarrier")
  ck(w!=null and w.ready_model,"live rendered guest object stage "+str(stage))
  if w==null or not w.ready_model:quit(1);return
  ck(app.layer.get_node_or_null("CarrierFieldChoice0")==null,"no ritual answer button stage "+str(stage))
  var before=s.g.duplicate(true)
  var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=w.part_point(0);w._gui_input(e)
  key(w,"ui_cancel");ck(s.g==before and w.active==-1,"gesture cancel restores actual object stage "+str(stage))
  drag(w,w.part_point(0),w.part_point(0).lerp(w.target_point(0),.2));await pause(.25)
  ck(s.g==before,"incomplete gesture changes no state stage "+str(stage))
  drag(w,w.part_point(1),w.target_point(1));await pause(.35)
  ck(s.g==before,"wrong physical action changes no state stage "+str(stage))
  w=app.layer.get_node_or_null("PhysicalCarrier")
  ck(w!=null and w.ready_model,"examiner remains accessible stage "+str(stage))
  if not is_instance_valid(w):quit(1);return
  if stage==1:
   w.selection=0;key(w,"ui_accept")
   for i in range(4):key(w,"ui_right")
   key(w,"ui_accept")
  else:drag(w,w.part_point(0),w.target_point(0))
  await pause(.5)
  ck(s.g.returnSpine.carrier_steps.size()==stage+1,"correct physical action commits earned native evidence "+str(stage))
  ck(s.g.returnSpine.carrier_steps[stage]==["letter","recording","refuge"][stage],"canonical receipt retained stage "+str(stage))
  if stage<2:ck(not s.flag("boss"),"does not resolve early")
 ck(s.flag("boss") and s.flag("carrierSeparated") and s.g.battle==null,"Channel Zero separated without combat, refuge preserved")
 ck(s.save_case("user://180-carrier-separated.json"),"native save records physical route")
 var restored=State.new();ck(restored.load_case("user://180-carrier-separated.json") and restored.flag("carrierSeparated") and restored.g.returnSpine.carrier_steps==["letter","recording","refuge"],"reload retains exact canonical receipts")
 ck(s.load_case("user://return-carrier-field-AWE-004.json"),"alternate starter case remains loadable")
 ck(s.start_carrier_combat().kind=="battle" and s.g.battle!=null,"combat route remains available and does not bind")
 print("LIVE CARRIER ",checks-failures,"/",checks);quit(int(failures>0))
