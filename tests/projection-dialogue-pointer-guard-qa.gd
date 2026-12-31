extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=State.new();ck(s.load_case("user://motel-register-authentic.json"),"actual continuous playthrough motel record")
 ck(s.projection_available() and s.g.map=="motel","real pending field can project")
 app.state=s;app.reduced_scene_motion=true;app.start_case();app.set_process(false);await process_frame
 var center=app.projection_button.get_global_transform_with_canvas()*(app.projection_button.size*.5)
 app.arm_projection_click_guard(center)
 ck(app.projection_pointer_guard,"pointer over newly revealed projection is guarded")
 var before=s.g.duplicate(true);app.projection_button.pressed.emit();await process_frame
 ck(app.modal and app.layer.name=="ProjectionConfirmation" and s.g==before,"repeated Continue location offers distinct confirmation without transfer")
 var cancel=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="STAY HERE")
 ck(cancel.size()==1,"explicit stay-through-cancel available")
 cancel[0].pressed.emit();await process_frame
 ck(not app.modal and s.g==before,"cancel preserves exact field state")
 app.arm_projection_click_guard(Vector2(-100,-100))
 ck(not app.projection_pointer_guard,"pointer away permits deliberate projection")
 app.screen.scale=Vector2(1.5,1.5)
 var performance_center=app.projection_button.get_global_transform_with_canvas()*(app.projection_button.size*.5)
 ck(app.projection_pointer_over(performance_center),"guard respects resized logical UI in performance mode")
 app.screen.scale=Vector2(2,2)
 app.arm_projection_click_guard(center);app.projection_button.pressed.emit();await process_frame
 var yes=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="PROJECT")
 ck(yes.size()==1 and not yes[0].get_global_rect().has_point(center),"explicit confirmation located off former Continue position")
 yes[0].pressed.emit();await create_timer(.9).timeout
 ck(s.g.map==State.Interstice.MAP,"deliberate confirmed projection commits normally")
 app.request_projection();await create_timer(.9).timeout
 ck(s.g.map=="motel","direct keyboard-style return remains available")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("PROJECTION DIALOGUE POINTER GUARD ",checks," checks / ",failures," failures");quit(int(failures>0))
