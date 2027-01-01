extends SceneTree
const Workbench=preload("res://scripts/LiveDeadAirWorkbench.gd")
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
func panel(mode:String,phase:String="handle"):
 var n=Workbench.new();n.configure(mode,0,true,phase);n.position=Vector2(12,12);n.size=Vector2(460,185);root.add_child(n)
 result="";n.operated.connect(func(a):result=a);return n
func run():
 var p=panel("woods");await process_frame
 ck(p.ready_model and p.order==[0,2,1] and result=="","actual scrambled instrument has no recorded result")
 await drag(p,p.part_point("MA_Echo1"),p.drop_point(2))
 ck(p.order==[0,1,2] and result=="","pointer reorder previews without commit")
 await drag(p,p.part_point("MA_Compare"),p.part_point("MA_Compare"));ck(result=="memetic_commit","aligned vocal pattern submits the native comparison")
 p.queue_free();await process_frame
 p=panel("studio");await process_frame
 await drag(p,p.part_point("MA_Phrase0"),p.drop_point())
 ck(result=="memetic_repeat_prediction","forecast slip invokes actual wrong-response identifier")
 p.queue_free();await process_frame
 p=panel("studio");await process_frame
 await drag(p,p.part_point("MA_Phrase1"),p.drop_point())
 ck(result=="memetic_speak_dark","observation selection speaks independent statement")
 p.queue_free();await process_frame
 p=panel("archive");await process_frame
 await drag(p,p.part_point("MA_Reel"),Vector2(8,8))
 ck(result=="","drop outside physical evidence sleeve is canceled")
 await drag(p,p.part_point("MA_Reel"),p.drop_point())
 ck(result=="memetic_seal_tape","actual reel drop submits seal command")
 p.queue_free();await process_frame
 p=panel("chamber");await process_frame
 await drag(p,p.part_point("MA_Plug"),p.drop_point())
 ck(result=="memetic_isolate_receiver","shared connector physical unplug submits native receiver isolation")
 p.queue_free();await process_frame
 p=panel("woods");await process_frame
 await drag(p,p.part_point("MA_Compare"),p.part_point("MA_Compare"))
 ck(result=="memetic_wrong","actual comparison of wrong arrangement emits native rejection")
 p.queue_free();await process_frame
 for mode in ["studio","archive","chamber"]:
  p=panel(mode,"attest");await process_frame
  ck(p.ready_model and p.controls==["MA_Record"],"only physical record contact available for "+mode)
  await drag(p,p.part_point("MA_Record"),p.part_point("MA_Record"))
  ck(result=="memetic_commit","physical final record contact for "+mode)
  p.queue_free();await process_frame
 p=panel("studio","verify");await process_frame
 await drag(p,p.part_point("MA_Record"),p.part_point("MA_Record"))
 ck(result=="memetic_verify_transcript","physical independent transcript witness")
 p.queue_free();await process_frame
 p=panel("chamber","sync");await process_frame
 await drag(p,p.part_point("MA_Plug"),p.drop_point())
 ck(result=="memetic_wrong","actual rejoining shared clock permits native wrong answer")
 p.queue_free();await process_frame
 print("MEMETIC WORKBENCH INPUT ",checks," checks / ",fails," failures")
 quit(int(fails>0))
