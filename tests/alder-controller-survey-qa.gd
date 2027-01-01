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
 ck(app.state.load_case("user://154-trail-before.json"),"native trail fixture")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 app.interact_world("alder-trail-test");await process_frame
 var tool=app.layer.get_node_or_null("AlderSurveyWorkbench")
 ck(tool!=null,"actual physical survey")
 if tool==null:quit(1);return
 await key(tool,KEY_ENTER)
 ck(tool.pending_record==0 and not tool.filed[0],"controller selects record without automatic plot")
 await key(tool,KEY_RIGHT);await key(tool,KEY_ENTER)
 ck(not tool.filed[0] and tool.pending_record==0,"wrong socket cannot file; recoverable")
 await key(tool,KEY_LEFT);await key(tool,KEY_ENTER)
 ck(tool.filed[0] and not tool.filed[1],"explicit first measured socket plots")
 await key(tool,KEY_ENTER);await key(tool,KEY_ENTER)
 ck(not tool.filed[1] and tool.pending_record==1,"second record cannot be auto-plotted")
 await key(tool,KEY_RIGHT);await key(tool,KEY_ENTER)
 ck(tool.filed.all(func(v):return v) and tool.reference==-1,"second socket confirmed without committing")
 await key(tool,KEY_ENTER)
 ck(tool.ready() and not app.state.g.observations.has("alder_trail_commit"),"focus operation prepares but never commits")
 await key(tool,KEY_ENTER)
 ck(root.gui_get_focus_owner()==app.layer.get_node("AttestAlderSurvey"),"controller confirm focuses explicit attestation")
 app.layer.get_node("AttestAlderSurvey").pressed.emit();await process_frame
 ck(app.state.g.observations.has("alder_trail_commit"),"explicit confirmation commits native route only once")
 app.queue_free();await process_frame
 print("ALDER CONTROLLER ",checks-fails,"/",checks);quit(int(fails>0))
