extends SceneTree
const S=preload("res://scripts/State.gd")
var count=0
var fails=0
func ck(ok:bool,msg:String):
 if ok:count+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func walk(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if str(p.id)==id and walk(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if str(d.to)==to:return walk(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func run():
 var s=S.new();s.set_ecology_enabled(false)
 look(s,"register");ck(s.register_recruit("Avery").ok,"registered")
 look(s,"story-punchclock");look(s,"story-quality-misdirected-mail")
 ck(door(s,"orientation") and s.complete_elevator(),"ordinary briefing route")
 look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"chose grounding")
 look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"filed search")
 ck(door(s,"lab") and s.complete_lab_intro(),"ordinary lab")
 look(s,"starter7");ck(s.choose("AWE-007"),"bound Facet")
 look(s,"training")
 var app=load("res://scenes/Main.tscn").instantiate()
 if OS.has_environment("HUD_CANDIDATE"):
  var candidate=load(OS.get_environment("HUD_CANDIDATE"))
  if candidate==null:push_error("candidate unavailable");quit(2);return
  app.set_script(candidate)
 root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 ck(is_instance_valid(root.gui_get_focus_owner()) and root.gui_get_focus_owner().name=="Lesson_Observe","guided practice initially focuses Observe")
 for pair in [["Observe","Lesson_Reconcile"],["Reconcile","Lesson_Guard"],["Guard","CalibrationComplete"]]:
  ck(s.action("move",pair[0]).ok,"earned "+pair[0])
  app.build_battle();await process_frame;await process_frame
  ck(is_instance_valid(root.gui_get_focus_owner()) and str(root.gui_get_focus_owner().name)==pair[1],"guided practice focus advances to "+pair[1])
 ck("Vale" in app.hint.text,"before lesson completion the objective names Vale")
 var r=s.action("calibrate","complete")
 ck(r.get("training_calibrated",false) and s.g.battle==null,"calibration committed")
 app.finish_battle(r,"AWE-010","calibrate");await process_frame
 ck(app.modal and is_instance_valid(app.layer),"actual calibration result sheet visible")
 ck("Rhea" in app.hint.text and app.hint.text==s.room_objective(),"visible HUD behind result describes the newly committed objective")
 ck(app.log_line.text.begins_with(str(int(s.g.credits))+" CR"),"HUD credits update before result is dismissed")
 app.close_panel();await process_frame
 ck("Rhea" in app.hint.text,"closing result retains correct objective")
 app.queue_free();await process_frame
 print("RESULT HUD QA ",count," checks / ",fails," failures");quit(1 if fails else 0)
