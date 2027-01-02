extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(sec:float):await create_timer(sec).timeout
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func drag(w,part:int,p:Vector2):
 press(w,w.point_for(part),true);move(w,p);press(w,p,false)
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3)
 var s=main.state
 ck(s.load_case("user://return-switch-offer.json"),"genuinely earned socket fixture")
 ck(s.start_direct_exposure("lab:return-switch").get("ok",false),"actual native ritual starts")
 var party=s.g.party.duplicate(true);main.start_case();await pause(.3)
 var w=main.layer.get_node_or_null("LiveReturnSwitch")
 ck(w!=null and w.ready_model and w.tactility_model,"real reconstructed 3D object instantiated in actual ritual")
 if w==null or not w.ready_model:quit(1);return
 ck(absf(w._dial_pointer(2,w.dial_target_point(2))-.75)<.03 and absf(w._dial_pointer(3,w.dial_target_point(3))-.375)<.03,"physical brass positions match normalized values")
 ck(w.vp is SubViewport and w.rig is Node3D and w.parts.size()==9,"live viewport and nine independently manipulable meshes")
 ck(main.layer.get_node_or_null("RitualInputMode")==null and main.layer.get_node_or_null("RitualTool_inscribe")==null,"legacy action/menu grid absent")
 w.dial_values=Vector2(.75,.375);w._update_reflections()
 ck(not w._tactility_child("PlatformInReflection").visible,"unaddressed glass stays blank even when needles coincide")
 w.dial_values=Vector2.ZERO;w._update_reflections()
 var before=s.g.duplicate(true);var start=w.point_for(0)
 press(w,start,true);move(w,start+Vector2(1,1));press(w,start+Vector2(1,1),false);await pause(.1)
 ck(s.g==before,"incomplete ticket drag is not a native turn")
 press(w,w.point_for(0),true);var target=w.drag_target(0);move(w,target);press(w,target,false);await pause(.2)
 ck(s.direct_exposure_details().relations.has("inscribe"),"ticket physically inserted commits canonical inscribe")
 ck(s.g.party==party,"artifact still protagonist-only")
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 ck(w!=null,"3D object remains after committed turn")
 if w==null:quit(1);return
 ck(is_equal_approx(w.parts[0].position.z,w.base[0].origin.z-.59),"ticket remains in reader")
 press(w,w.point_for(1),true);target=w.drag_target(1);move(w,target);press(w,target,false);await pause(.2)
 ck(s.direct_exposure_details().relations.has("anchor"),"clamp physically set commits native anchor")
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 if w==null:quit(1);return
 before=s.g.duplicate(true)
 drag(w,2,w.dial_target_point(2));await pause(.1)
 ck(s.g==before,"one aligned dial is an uncommitted draft")
 ck(not w._tactility_child("PlatformInReflection").visible,"incomplete alignment does not show destination")
 ck(absf(w.dial_values.x-.75)<=.08,"phase dial matches physical calibration mark")
 drag(w,3,w.dial_target_point(3));await pause(.2)
 ck(s.direct_exposure_details().relations.has("attune"),"both real dials align before one native turn")
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 if w==null:quit(1);return
 ck(w._tactility_child("PlatformInReflection").visible,"actual attune receipt reveals canonical platform reflection")
 # Controller-equivalent input manipulates the real lever rather than a menu.
 w.focus_part=4;key(w,"ui_accept")
 for i in range(4):key(w,"ui_up")
 key(w,"ui_accept");await pause(.3)
 ck(s.g.returnSpine.artifact=="bound" and not s.direct_exposure_active(),"lever operation seals valid native relation")
 ck(s.g.party==party and s.g.directExposure.resolved.is_empty(),"no creature, reward or party mutation")
 ck(not s.enter_realm("dark").get("ok",false),"independent tether still required")
 ck(s.save_case("user://177-live-return-bound.json"),"actual final receipt saved")
 var loaded=load("res://scripts/State.gd").new();ck(loaded.load_case("user://177-live-return-bound.json") and loaded.g.returnSpine.artifact=="bound","bound receipt survives reload")
 ck(s.load_case("user://return-switch-mid.json"),"old active ritual case loaded")
 main.start_case();await pause(.3)
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 ck(w!=null and w.ready_model and is_equal_approx(w.parts[0].position.z,w.base[0].origin.z-.59),"old save resumes on real physical object with ticket in slot")
 if w!=null:
  before=s.g.duplicate(true)
  key(w,"ui_accept");key(w,"ui_cancel")
  ck(s.g==before,"controller cancels draft without native turn")
  key(w,"ui_cancel");await pause(.2)
  ck(not s.direct_exposure_active() and s.g.returnSpine.artifact=="socketed","step back retains original unbound artifact")
 ck(s.load_case("user://return-switch-offer.json"),"reload original earned case for alternate order")
 ck(s.start_direct_exposure("lab:return-switch").get("ok",false),"native alternate exposure admitted")
 main.start_case();await pause(.3)
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 drag(w,0,w.drag_target(0));await pause(.2)
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 drag(w,2,w.dial_target_point(2));await pause(.1)
 drag(w,3,w.dial_target_point(3));await pause(.2)
 ck(s.direct_exposure_details().relations.has("attune") and not s.direct_exposure_details().relations.has("anchor"),"ticket then attune is native valid before LAB catch")
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 drag(w,1,w.drag_target(1));await pause(.2)
 ck(s.direct_exposure_details().relations.has("anchor"),"LAB catch after attune preserved")
 w=main.layer.get_node_or_null("LiveReturnSwitch")
 drag(w,4,w.drag_target(4));await pause(.25)
 ck(s.g.returnSpine.artifact=="bound" and s.g.map=="lab","alternate order seals without departure")
 print("LIVE SWITCH ",checks-fails,"/",checks);quit(int(fails>0))
