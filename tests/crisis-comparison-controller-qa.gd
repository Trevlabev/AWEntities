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
 var t=app.layer.get_node_or_null("CrisisComparisonWorkbench")
 if t==null:quit(1);return
 var prior=app.state.g.duplicate(true)
 await key(t,KEY_ENTER);await key(t,KEY_RIGHT);await key(t,KEY_ENTER)
 ck(t.placed[1]=="water" and app.state.g==prior,"A/Enter selects then places without native commit")
 await key(t,KEY_RIGHT);await key(t,KEY_ENTER);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
 ck(t.placed[2]=="fracture","controller wraps to third bank")
 await key(t,KEY_RIGHT);await key(t,KEY_ENTER);await key(t,KEY_ENTER)
 ck(t.placed==["fold","water","fracture"] and t.ready() and app.state.g==prior,"all three readings manually selected")
 ck(root.gui_get_focus_owner()==app.layer.get_node("AttestCrisisComparison"),"focus moves to explicit filing, no automatic commit")
 app.layer.get_node("AttestCrisisComparison").pressed.emit();await process_frame
 ck(app.state.g.observations.has("crisis-independent-banks"),"explicit filing commits once")
 print("CRISIS CONTROLLER ",count-fails,"/",count);quit(int(fails>0))
