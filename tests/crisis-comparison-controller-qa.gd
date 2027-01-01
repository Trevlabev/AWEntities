extends SceneTree
var count=0
var fails=0
func ck(ok:bool,m:String):
 count+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func key(control:Control,k:int):
 var ev=InputEventKey.new();ev.keycode=k;ev.physical_keycode=k;ev.pressed=true
 control._gui_input(ev);await process_frame
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://episode-zero-qualified-AWE-004.json"),"earned fixture")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 var e=app.state.interference_postcredits("user://162-controller.json")
 ck(e.get("id")=="INT-10" and app.state.interference_acknowledge("INT-10","user://162-controller.json"),"real incident accepted")
 app.load_map();app.show_crisis_comparison(app.close_panel);await process_frame
 var t=app.layer.get_node_or_null("LiveArchiveInstrument")
 if t==null:quit(1);return
 var prior=app.state.g.duplicate(true)
 await key(t,KEY_ENTER);await key(t,KEY_RIGHT);await key(t,KEY_ENTER)
 ck(t.assigned[1]==0 and app.state.g==prior,"A/Enter selects then places without native commit")
 await key(t,KEY_ENTER);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
 ck(t.assigned[2]==1,"controller wraps to third bank")
 await key(t,KEY_ENTER);await key(t,KEY_RIGHT);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
 ck(t.assigned==[2,0,1] and t.can_file() and app.state.g==prior,"all three readings manually selected")
 ck(root.gui_get_focus_owner()==t and t.controls[t.focus_idx]=="AR_Record","focus moves to explicit filing, no automatic commit")
 await key(t,KEY_ENTER);await key(t,KEY_ENTER);await process_frame
 ck(app.state.g.observations.has("crisis-independent-banks"),"explicit filing commits once")
 print("CRISIS CONTROLLER ",count-fails,"/",count);quit(int(fails>0))
