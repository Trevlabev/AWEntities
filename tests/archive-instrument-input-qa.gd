extends SceneTree
const S=preload("res://scripts/State.gd")
var checked=0
var failures=0
func ck(ok:bool,t:String):
 checked+=1
 if ok:print("PASS ",t)
 else:failures+=1;printerr("FAIL ",t)
func _initialize():call_deferred("run")
func key(n:Control,action:String):
 var e=InputEventAction.new();e.action=action;e.pressed=true;n._gui_input(e);await process_frame
func touch(n:Control,a:Vector2,b:Vector2):
 var e=InputEventScreenTouch.new();e.index=0;e.pressed=true;e.position=a;n._gui_input(e);await process_frame
 var m=InputEventScreenDrag.new();m.index=0;m.position=b;n._gui_input(m);await process_frame
 e=InputEventScreenTouch.new();e.index=0;e.pressed=false;e.position=b;n._gui_input(e);await process_frame
func app_for(file:String):
 var s=S.new();ck(s.load_case("user://"+file+".json"),"earned "+file)
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=true;a.start_case();await process_frame;return a
func press_pair(n:Control):
 await key(n,"ui_accept");await key(n,"ui_accept");await process_frame
func run():
 var a=await app_for("188-ordinary-plan-read")
 a.interact_world("ordinary-plan");await process_frame
 var n=a.layer.get_node_or_null("LiveArchiveInstrument")
 ck(n!=null and n.ready_model and n.reading_only,"physical plan reader")
 if n==null:quit(1);return
 var before=a.state.g.duplicate(true)
 n.focus_idx=0;await press_pair(n);ck(n.seen==[0] and not n.can_file() and a.state.g==before,"controller examines original only")
 await press_pair(n);ck(n.seen==[0,1] and n.can_file() and a.state.g==before,"second measured page selected without commit")
 await press_pair(n);ck(a.state.g.ordinaryHours.records.has("plan"),"controller files both pages")
 n=a.layer.get_node_or_null("LiveArchiveInstrument")
 if n==null:quit(1);return
 before=a.state.g.duplicate(true);n.focus_idx=1
 await key(n,"ui_accept");await key(n,"ui_right");await key(n,"ui_cancel")
 ck(n.category==-1 and a.state.g==before,"controller cancel restores unfiled category")
 n.focus_idx=1;await key(n,"ui_accept");await key(n,"ui_right");await key(n,"ui_accept")
 ck(n.category==1 and a.state.g==before,"controller seats independent geometry tag")
 await press_pair(n);ck(a.state.g.ordinaryHours.classified.has("plan"),"controller files correct geometry")
 a.queue_free();await process_frame
 a=await app_for("188-crisis-before")
 a.show_crisis_comparison(a.close_panel);await process_frame;n=a.layer.get_node_or_null("LiveArchiveInstrument")
 ck(n!=null and n.ready_model,"live original photographs")
 if n==null:quit(1);return
 before=a.state.g.duplicate(true)
 await touch(n,n.part_point("AR_Card0"),Vector2(50,175))
 ck(n.assigned==[-1,-1,-1] and a.state.g==before,"off-target touch leaves no placement")
 await touch(n,n.part_point("AR_Card0"),n.drop_point(1))
 await touch(n,n.part_point("AR_Card1"),n.drop_point(2))
 await touch(n,n.part_point("AR_Card2"),n.drop_point(0))
 ck(n.assigned==[2,0,1] and a.state.g==before,"touch drag prepares all three real photographs")
 await touch(n,n.part_point("AR_Record"),n.part_point("AR_Record"));await process_frame
 ck(a.state.g.observations.has(S.CRISIS_COMPARISON_ID),"touch records actual native observation")
 a.queue_free();await process_frame
 print("ARCHIVE INPUT ",checked-failures,"/",checked);quit(int(failures>0))
