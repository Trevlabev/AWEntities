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
func tap(w,part:int):
 var p=w.point_for(part);press(w,p,true);press(w,p,false)
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3)
 var s=main.state
 ck(s.load_case("user://return-heart-exit.json"),"genuinely earned heart exit fixture")
 ck(s.return_from_heart().get("ok",false),"native doorway return")
 s.g.x=13;s.g.y=8
 ck(s.interact("return-switch").kind=="liminalAstralReturn","actual debrief gates switch test")
 ck(s.acknowledge_liminal("astral_return"),"native Meridian debrief acknowledgement")
 main.start_case();await pause(.3)
 var r=s.interact("return-switch");ck(r.kind=="returnSwitch" and r.stage=="test","actual recovered stage")
 main.handle(r);await pause(.3)
 var w=main.layer.get_node_or_null("LiveReturnExamination")
 ck(w!=null and w.ready_model,"live 3D examination exists")
 if w==null or not w.ready_model:quit(1);return
 ck(w.allowed==[4,10] and w.switch_body.transform!=w.seat_pose,"test is unseated, independent lamp and physical toggle only")
 var before=s.g.duplicate(true)
 tap(w,10);await pause(.3)
 ck(s.g==before and not w.committed,"early lamp press cannot commit test")
 press(w,w.point_for(4),true);move(w,w.point_for(4)+Vector2(0,-1));press(w,w.point_for(4)+Vector2(0,-1),false)
 ck(s.g==before and not w.toggle_tested,"abandoned lever draft consumes nothing")
 press(w,w.point_for(4),true);var dest=w.drag_target(4);move(w,dest);press(w,dest,false);await pause(.2)
 ck(w.toggle_tested and s.g==before,"actual toggle operation changes only transient visual reading")
 tap(w,10);await pause(.3)
 ck(s.g.returnSpine.artifact=="examined","separate lamp verifies native test")
 main.close_panel();await pause(.3)
 r=s.interact("return-switch");ck(r.kind=="returnSwitch" and r.stage=="socket","native socket stage")
 main.handle(r);await pause(.3)
 w=main.layer.get_node_or_null("LiveReturnExamination")
 ck(w!=null and w.ready_model and w.allowed==[0,9],"socket stage uses physical ticket and artifact")
 if w==null or not w.ready_model:quit(1);return
 before=s.g.duplicate(true)
 press(w,w.point_for(9),true);dest=w.drag_target(9);move(w,dest);press(w,dest,false);await pause(.3)
 ck(w.switch_seated and s.g==before and w.switch_body.transform.is_equal_approx(w.seat_pose),"physical body seated; address still required")
 press(w,w.point_for(0),true);dest=w.drag_target(0);move(w,dest);press(w,dest,false);await pause(.3)
 ck(s.g.returnSpine.artifact=="socketed","ticket and seated artifact commit native stage")
 main.close_panel();await pause(.3)
 ck(s.start_direct_exposure("lab:return-switch").get("ok",false),"direct ritual admission unchanged")
 for act in ["inscribe","anchor","attune","seal"]:ck(s.direct_exposure_action(act).get("ok",false),"native ritual still accepts "+act)
 ck(s.g.returnSpine.artifact=="bound" and not s.enter_realm("dark").get("ok",false),"bound alone does not allow passage")
 main.close_panel();await pause(.3)
 r=s.interact("return-switch");ck(r.kind=="returnSwitch" and r.stage=="prepare","native independent tether stage")
 main.handle(r);await pause(.3)
 w=main.layer.get_node_or_null("LiveReturnExamination")
 ck(w!=null and w.ready_model and w.allowed==[5,10],"prepare stage is physical collar and lamp")
 if w==null or not w.ready_model:quit(1);return
 before=s.g.duplicate(true)
 tap(w,10);await pause(.3)
 ck(s.g==before and not w.committed,"lamp before optical check not accepted")
 tap(w,5);await pause(.3)
 ck(w.optical_tested and s.g==before,"independent collar reading is local until tether checked")
 tap(w,10);await pause(.3)
 ck(s.g.returnSpine.artifact=="ready","physical second observation verifies native tether")
 ck(s.save_case("user://178-switch-exam-ready.json"),"native full ready state saved")
 print("LIVE SWITCH EXAMINATION ",checks-fails,"/",checks);quit(int(fails>0))
