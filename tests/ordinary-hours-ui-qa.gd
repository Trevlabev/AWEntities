extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://fabula-optional-complete.json"),"actual completed record")
 app.start_case();await process_frame
 ck(app.state.g.ordinaryHours.phase=="idle","update does not auto-accept interlude")
 ck(app.world.get_node_or_null("Objects/Point_ordinary-start")!=null,"actual physical assignment folder visible")
 ck(app.state.objective_guide().label.contains("ORDINARY HOURS"),"live guidance targets new folder")
 ck(go(app.state,"ordinary-start"),"actual route to assignment")
 app.interact_world("ordinary-start");await process_frame
 ck(app.layer.name=="OrdinaryHoursCase" and app.layer.get_node_or_null("OrdinaryAction_start")!=null,"actual input opens interlude panel")
 var before=app.state.g.duplicate(true)
 app.layer.get_node("OrdinaryAction_start").pressed.emit();await process_frame
 # Post-credit physical crisis and witness dialogue now precede admission.
 if not before.interference.committed.has("INT-10"):
  ck(app.state.g.interference.pending.has("INT-10"),"actual crisis committed before Ordinary Hours admission")
  for i in range(25):
   if not app.state.g.interference.pending.has("INT-10"):break
   app.advance_page();await process_frame
  ck(app.state.g.interference.committed.has("INT-10") and not app.state.g.interference.pending.has("INT-10"),"actual crisis dialogue acknowledgement")
 ck(app.state.g.ordinaryHours.phase=="collecting" and app.state.g.credits==before.credits,"accepting case changes native state, not credits")
 ck(app.layer.name=="BureauSpeakerDialogue","authored opening dialogue displayed")
 app.close_panel();await process_frame
 ck(app.current_field_objective().contains("signed transfer"),"HUD immediately explains next collection")
 app.show_journal();await process_frame
 ck(app.layer.find_child("OrdinaryHoursAssignment",true,false)!=null,"case dossier includes active interlude")
 app.close_panel();await process_frame
 var saved=State.new();ck(saved.load_case() and saved.g.ordinaryHours.phase=="collecting","actual acceptance saved")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("ORDINARY HOURS UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
