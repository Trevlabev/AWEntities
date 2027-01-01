extends SceneTree
var fails=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(sec:float):await create_timer(sec).timeout
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,to:String)->bool:
 if s.g.map==to:return true
 for d in s.map_data().doors:
  if d.to!=to:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func action(s,id:String,value:String)->bool:
 if not go(s,id):ck(false,"near "+id);return false
 var r=s.ordinary_hours_action(id,value,"user://ordinary-174-qa.json")
 ck(r.get("ok",false),"native "+id+" / "+value)
 return r.get("ok",false)
func snap(name:String):
 if OS.get_environment("QA_OUT").is_empty():return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func mouse(tool:Control,p:Vector2,pressed:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=pressed
 tool._gui_input(e)
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.25)
 var s=main.state
 if not s.load_case("user://episode-zero-qualified-AWE-004.json"):ck(false,"earned Episode Zero fixture");quit(1);return
 s.set_ecology_enabled(false)
 if s.g.map!="operations":
  if not door(s,"operations"):ck(false,"reachable Operations");quit(1);return
 var ev=s.interference_postcredits("user://ordinary-174-qa.json")
 if ev.get("id","")=="INT-10":ck(s.interference_acknowledge("INT-10","user://ordinary-174-qa.json"),"actual crisis acknowledged")
 if not action(s,"ordinary-start","start"):quit(1);return
 if not action(s,"ordinary-plan","inspect"):quit(1);return
 main.start_case();await pause(.3)
 main.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-plan"));await pause(.2)
 ck(is_instance_valid(main.layer) and main.layer.name=="OrdinaryDocumentDesk","actual inspected plan opens physical filing desk")
 if main.layer.name!="OrdinaryDocumentDesk":print("ORDINARY DOCUMENT ",checks-fails,"/",checks);quit(1);return
 var work=main.layer.get_node("LiveArchiveInstrument") as Control
 ck(work!=null and work.ready_model and not work.can_file(),"unclassified document has no preselected category")
 if work==null:quit(1);return
 await snap("01-unfiled")
 mouse(work,work.part_point("AR_Card0"),true);mouse(work,work.drop_point(0),false)
 ck(work.can_file() and not s.g.ordinaryHours.classified.has("plan"),"physically choosing incorrect stamp is still provisional")
 mouse(work,work.part_point("AR_Record"),true);mouse(work,work.part_point("AR_Record"),false);await pause(.3)
 ck(not s.g.ordinaryHours.classified.has("plan"),"wrong classification rejected without mutation")
 work=main.layer.get_node("LiveArchiveInstrument")
 mouse(work,work.part_point("AR_Card1"),true);mouse(work,work.drop_point(0),false)
 ck(work.can_file() and not s.g.ordinaryHours.classified.has("plan"),"physical geometry stamp selected; no auto-commit")
 await snap("02-pending-stamp")
 mouse(work,work.part_point("AR_Record"),true);mouse(work,work.part_point("AR_Record"),false);await pause(.3)
 ck(s.g.ordinaryHours.classified.has("plan"),"correct stamp files actual native plan")
 ck(s.g.ordinaryHours.records.has("plan") and s.g.ordinaryHours.phase=="collecting","independent original preserved, phase not skipped")
 ck(s.save_case("user://ordinary-doc-174.json"),"save real classification")
 var q=load("res://scripts/State.gd").new()
 ck(q.load_case("user://ordinary-doc-174.json") and q.g.ordinaryHours.classified.has("plan"),"classification persists")
 # Check the other independent documents with real controller-equivalent
 # actions. They retain their distinct native classifications.
 main.close_panel()
 ck(door(s,"lab") and door(s,"orientation"),"walk to access log")
 if not action(s,"ordinary-access","inspect"):quit(1);return
 main.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-access"));await pause(.2)
 work=main.layer.get_node("LiveArchiveInstrument")
 for keyname in ["ui_right","ui_right","ui_accept","ui_right","ui_accept"]:
  var key=InputEventAction.new();key.action=keyname;key.pressed=true;work._gui_input(key)
 ck(work.can_file() and not s.g.ordinaryHours.classified.has("access"),"controller places third category without claiming evidence")
 mouse(work,work.part_point("AR_Record"),true);mouse(work,work.part_point("AR_Record"),false);await pause(.5);ck(s.g.ordinaryHours.classified.has("access"),"native reader acceptance classified")
 main.close_panel();ck(door(s,"reception"),"walk to transfer document")
 if not action(s,"ordinary-transfer","inspect"):quit(1);return
 main.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-transfer"));await pause(.2)
 work=main.layer.get_node("LiveArchiveInstrument")
 mouse(work,work.part_point("AR_Card0"),true);mouse(work,work.drop_point(0),false);mouse(work,work.part_point("AR_Record"),true);mouse(work,work.part_point("AR_Record"),false);await pause(.5)
 ck(s.g.ordinaryHours.classified.has("transfer") and s.g.ordinaryHours.phase=="ready","all three physical classifications enable existing control test")
 print("ORDINARY DOCUMENT ",checks-fails,"/",checks);quit(int(fails>0))
