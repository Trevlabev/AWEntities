extends SceneTree
const Workbench=preload("res://scripts/MemeticWorkbench.gd")
var checks=0;var fails=0
var result:String
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:fails+=1;push_error(why)
func _initialize():call_deferred("run")
func drag(n:Control,a:Vector2,b:Vector2):
 var t=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=t*a;root.push_input(e,true);await process_frame
 var mm=InputEventMouseMotion.new();mm.button_mask=MOUSE_BUTTON_MASK_LEFT;mm.position=t*b;root.push_input(mm,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=t*b;root.push_input(e,true);await process_frame
func panel(mode:String):
 var n=Workbench.new();n.configure(mode,null,0);n.position=Vector2(12,12);n.size=Vector2(442,164);root.add_child(n)
 result="";n.operated.connect(func(a):result=a);return n
func run():
 var p=panel("woods");await process_frame
 ck(p.current_action()=="memetic_wrong","scrambled echo is not a free answer")
 await drag(p,Vector2(216,114),Vector2(344,114))
 ck(p.order==[0,1,2] and result=="","pointer reorder previews without commit")
 p.send_action();ck(result=="memetic_commit","aligned vocal pattern submits the native comparison")
 p.queue_free();await process_frame
 p=panel("studio");await process_frame
 await drag(p,Vector2(120,53),Vector2(357,72))
 ck(result=="memetic_repeat_prediction","forecast slip invokes actual wrong-response identifier")
 p.queue_free();await process_frame
 p=panel("studio");await process_frame
 await drag(p,Vector2(120,105),Vector2(357,72))
 ck(result=="memetic_speak_dark","observation selection speaks independent statement")
 p.queue_free();await process_frame
 p=panel("archive");await process_frame
 await drag(p,Vector2(90,77),Vector2(185,130))
 ck(result=="","drop outside physical evidence sleeve is canceled")
 await drag(p,Vector2(90,77),Vector2(330,74))
 ck(result=="memetic_seal_tape","actual reel drop submits seal command")
 p.queue_free();await process_frame
 p=panel("chamber");await process_frame
 await drag(p,Vector2(238,77),Vector2(367,74))
 ck(result=="memetic_isolate_receiver","shared connector physical unplug submits native receiver isolation")
 p.queue_free();await process_frame
 print("MEMETIC WORKBENCH INPUT ",checks," checks / ",fails," failures")
 quit(int(fails>0))
