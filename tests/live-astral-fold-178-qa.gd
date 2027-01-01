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
 ck(s.load_case("user://return-before-fold.json"),"genuinely earned pre-fold case")
 main.start_case();await pause(.3)
 var r=s.interact("astral-fold-console");ck(r.kind=="liminalFold","real field console")
 main.handle(r);await pause(.3)
 var w=main.layer.get_node_or_null("LiveAstralFold")
 ck(w!=null and w.ready_model,"authored 3D fold planes and lens loaded")
 if w==null or not w.ready_model:quit(1);return
 ck(w.draft==[2,0] and w.orientation()==0,"initial marked edges are visibly apart")
 ck(main.layer.get_node_or_null("FoldOrientation0")==null,"legacy answer buttons removed")
 var before=s.g.duplicate(true)
 tap(w,2);await pause(.35)
 ck(s.g==before and not s.g.traversal.has("astral-fold"),"wrong orientation never opens bridge")
 w=main.layer.get_node_or_null("LiveAstralFold");ck(w!=null and w.draft==[2,0],"wrong reading returns to physical object")
 if w==null:quit(1);return
 w.selected=0;key(w,"ui_accept");key(w,"ui_right");key(w,"ui_cancel")
 ck(w.draft==[2,0] and s.g==before,"cancel restores independent slab draft")
 drag(w,0,w.mark_point(0,0));await pause(.2)
 ck(w.draft[0]==0 and w.draft[1]==0 and s.g==before,"only left physical plane moves")
 drag(w,1,w.mark_point(1,2));await pause(.2)
 ck(w.draft==[0,2] and w.orientation()==1 and s.g==before,"gold marks align, entity state remains uncommitted")
 tap(w,2);await pause(.65)
 ck(s.g.traversal.has("astral-fold"),"physical verification commits canonical bridge")
 ck(s.save_case("user://178-fold-ready.json"),"real bridge crossing state saved")
 var loaded=load("res://scripts/State.gd").new()
 ck(loaded.load_case("user://178-fold-ready.json") and loaded.g.traversal.has("astral-fold"),"crossing persists on existing save schema")
 print("LIVE ASTRAL FOLD ",checks-fails,"/",checks);quit(int(fails>0))
