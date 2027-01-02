extends SceneTree
const D=preload("res://scripts/MemeticDomain.gd")
var checks=0
var failed=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failed+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func pause(t:float):await create_timer(t).timeout
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;w._gui_input(e)
func drag(w,g:float):
 var a=w.part_point("MA_Fader");var b=w.fader_point(0).lerp(w.fader_point(1),g)
 press(w,a,true);var ev=InputEventMouseMotion.new();ev.position=b;w._gui_input(ev);press(w,b,false)
func click(w,n:String):
 var p=w.part_point(n);press(w,p,true);press(w,p,false)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause(.2)
 ck(m.state.load_case("user://155-intervention-assembly.json"),"earned native audience fixture")
 m.reduced_scene_motion=true;m.start_case();await pause(.2)
 var row=D.spec_for_map(m.state.g.map);m.interact_world(row.points[2]);await pause(.2)
 var w=m.layer.get_node_or_null("LiveMemeticIntervention")
 ck(w!=null and w.ready_model and w.tactility_chorus,"actual 3D distinct choir chassis")
 if w==null or not w.ready_model:quit(1);return
 var original=m.state.g.duplicate(true);var witness=w.nodes.MA_Witness.transform
 ck(w.horn_nodes.size()==3 and w.nodes.MA_Mask.visible,"three red horns and obscured lone witness")
 click(w,"MA_Record");await pause(.1)
 ck(w.controls[w.focus]=="MA_Fader" and m.state.g==original,"record before fader release redirects without receipt")
 drag(w,.65);await pause(.1);ck(w.reference_ready and w.gain>.25 and w.nodes.MA_Mask.visible,"physical slider changes collective only")
 click(w,"MA_Record");await pause(.2)
 ck(m.state.g==original and m.layer.get_node_or_null("LiveMemeticIntervention")==w and w.gain>.25 and not w.locked,"wrong native answer preserves draft and state")
 w._set_gain(.2501);ck(w.nodes.MA_Mask.visible,".2501 stays masked")
 w._set_gain(.25);ck(not w.nodes.MA_Mask.visible,".25 physical mask retracts")
 ck(w.nodes.MA_Witness.transform==witness,"independent horn stays unchanged")
 drag(w,.20);await pause(.1);ck(w.reference_ready and w.gain<=.25,"pointer moves to clear range")
 click(w,"MA_Record");await pause(.2)
 ck(D.completed(m.state.g,row),"actual native committed independent witness")
 ck(m.state.save_case("user://tactility-chorus-settled.json"),"save committed native result")
 var field=m.world.get_node_or_null("MemeticDomainField")
 if field==null:field=m.world.find_child("MemeticDomainField",true,false)
 ck(field!=null and field.settled,"actual world transformation follows receipt")
 if field!=null:ck(field.material_pairs.size()==4 and field.material_pairs.all(func(v):return v.open.visible),"original four chairs show canonical opened material state")
 m.close_panel();m.state.load_case("user://tactility-chorus-settled.json");m.start_case();await pause(.3)
 ck(D.completed(m.state.g,row),"reload settled, no invented flag")
 print("TACTILITY CHORUS ",checks-failed,"/",checks);quit(int(failed>0))
