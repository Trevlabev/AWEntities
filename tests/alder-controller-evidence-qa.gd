extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func key(control:Control,k:int):
 var ev=InputEventKey.new();ev.keycode=k;ev.physical_keycode=k;ev.pressed=true
 control._gui_input(ev);await process_frame
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://154-evidence-before.json"),"native evidence fixture")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 app.interact_world("alder-theo");await process_frame
 var t=app.layer.get_node_or_null("AlderEvidenceTable")
 ck(t!=null,"actual evidence table")
 if t==null:quit(1);return
 await key(t,KEY_ENTER);await key(t,KEY_RIGHT);await key(t,KEY_ENTER)
 await key(t,KEY_RIGHT);await key(t,KEY_ENTER);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
 await key(t,KEY_RIGHT);await key(t,KEY_ENTER);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
 ck(t.ready() and app.state.g.alderBasin.phase=="investigating","keyboard sorting prepares all three independent relationships")
 await key(t,KEY_ENTER)
 ck(root.gui_get_focus_owner()==app.layer.get_node("CompareAlderEvidence"),"confirmation focus reached without pointer")
 app.layer.get_node("CompareAlderEvidence").pressed.emit();await process_frame
 ck(app.state.g.alderBasin.phase=="surveying","explicit confirmation changes native phase")
 print("ALDER EVIDENCE CONTROLLER ",checks-fails,"/",checks);quit(int(fails>0))
