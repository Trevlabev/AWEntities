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
func key(tool:Control,name:String):
 var e=InputEventAction.new();e.action=name;e.pressed=true;tool._gui_input(e)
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
 if not action(s,"ordinary-plan","inspect") or not action(s,"ordinary-plan","geometry"):quit(1);return
 if not door(s,"lab") or not door(s,"orientation"):ck(false,"reach Personnel");quit(1);return
 if not action(s,"ordinary-access","inspect") or not action(s,"ordinary-access","acceptance"):quit(1);return
 if not door(s,"reception") or not action(s,"ordinary-transfer","inspect") or not action(s,"ordinary-transfer","authorization"):quit(1);return
 if not door(s,"orientation") or not door(s,"lab") or not action(s,"ordinary-lab","control") or not door(s,"orientation"):quit(1);return
 if not action(s,"ordinary-employee","consent") or not action(s,"ordinary-marker","marker") or not action(s,"ordinary-panel","test"):quit(1);return
 ck(s.g.ordinaryHours.phase=="manifested" and not s.g.ordinaryHours.badge_removed,"authentic manifested scene, no badge claim")
 ck(s.save_case("user://ordinary-174-manifested.json"),"saved prior to physical test")
 ck(go(s,"ordinary-employee"),"walk to Maren")
 main.start_case();await pause(.5)
 main.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-employee"));await pause(.2)
 ck(is_instance_valid(main.layer) and main.layer.name=="OrdinaryBadgeExperiment","real employee offer opens physical badge experiment")
 if not is_instance_valid(main.layer) or main.layer.name!="OrdinaryBadgeExperiment":print("ORDINARY TRACE ",checks-fails,"/",checks);quit(1);return
 var tool=main.layer.get_node_or_null("PhysicalOrdinary")
 ck(tool!=null and tool.ready_model and not tool.placed,"fresh live badge is not seated")
 if tool==null or not tool.ready_model:quit(1);return
 await snap("01-card-at-maren")
 var p=tool.part_point(0);var q=tool.target_point(0)
 mouse(tool,p,true);mouse(tool,p.lerp(q,.25),false)
 ck(not tool.placed and not s.g.ordinaryHours.badge_removed,"wrong drop does not mutate")
 tool.selection=0;key(tool,"ui_accept")
 for i in range(4):key(tool,"ui_right")
 key(tool,"ui_accept")
 ck(tool.placed and not s.g.ordinaryHours.badge_removed,"controller equivalent moves actual card without auto-commit")
 tool.selection=0;key(tool,"ui_accept")
 for i in range(4):key(tool,"ui_left")
 key(tool,"ui_accept")
 ck(not tool.placed,"controller reverses uncommitted placement")
 mouse(tool,tool.part_point(0),true);mouse(tool,tool.target_point(0),false)
 ck(tool.placed and not s.g.ordinaryHours.badge_removed,"actual drag aligns badge on independent tray, no mutation before record")
 await pause(.55);await snap("02-badge-on-tray")
 mouse(tool,tool.part_point(1),true);mouse(tool,tool.part_point(1),false);await pause(.8)
 ck(s.g.ordinaryHours.badge_removed and not s.g.ordinaryHours.response_observed,"native consent-based badge removal committed")
 main.close_panel();main.refresh_field_objects();await pause(.8)
 var badge=main.world.get_node_or_null("Objects/OrdinaryBadgeOnTray")
 var entity=main.world.get_node_or_null("Objects/Point_ordinary-manifestation")
 ck(is_instance_valid(badge) and is_instance_valid(entity) and entity.get_meta("ordinary_follow_badge",false),"actual world displays badge and manifestation follows it")
 await snap("03-world-test")
 ck(go(s,"ordinary-manifestation"),"walk to actual manifestation")
 main.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-manifestation"));await pause(.2)
 ck(main.layer.name=="OrdinaryBadgeObservation","observe through physical comparison interface")
 if main.layer.name!="OrdinaryBadgeObservation":quit(1);return
 var lens=main.layer.get_node_or_null("PhysicalOrdinary")
 ck(lens!=null and lens.ready_model and lens.seen.is_empty(),"two actual witness positions required before observation")
 ck(main.layer.has_node("OrdinaryBadgeBattle") and lens.parts.size()==3,"supervised encounter and physical disconnection remain available")
 if lens==null:quit(1);return
 mouse(lens,lens.part_point(0),true);mouse(lens,lens.lens_point(0),false);await pause(.2)
 ck(lens.seen.size()==1 and not s.g.ordinaryHours.response_observed,"one witness is insufficient")
 mouse(lens,lens.part_point(0),true);mouse(lens,lens.lens_point(1),false);await pause(.2)
 ck(lens.seen.size()==2 and not s.g.ordinaryHours.response_observed,"both witnesses show badge and entity correlation")
 await snap("04-observation")
 mouse(lens,lens.part_point(1),true);mouse(lens,lens.part_point(1),false);await pause(.4);ck(s.g.ordinaryHours.response_observed,"physical comparison commits existing native response")
 var restored=load("res://scripts/State.gd").new()
 ck(s.save_case("user://ordinary-174-observed.json") and restored.load_case("user://ordinary-174-observed.json") and restored.g.ordinaryHours.response_observed,"native persistence")
 main.close_panel()
 ck(action(s,"ordinary-manifestation","separate"),"existing alternate resolution retained")
 main.refresh_field_objects();await pause(.3)
 ck(not is_instance_valid(main.world.get_node_or_null("Objects/OrdinaryBadgeOnTray")),"badge no longer staged after resolution")
 print("ORDINARY TRACE ",checks-fails,"/",checks);quit(int(fails>0))
