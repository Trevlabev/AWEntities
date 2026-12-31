extends SceneTree
const S=preload("res://scripts/State.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok:bool,desc:String):
 checks+=1
 if ok:print("PASS ",desc)
 else:failures+=1;push_error(desc)
func line_text(row:Node)->String:
 if row==null:return ""
 return " ".join(row.find_children("*","Label",true,false).map(func(l):return str(l.text)))
func capture(name:String):
 if DisplayServer.get_name()=="headless" or OS.get_environment("EVIDENCE").is_empty():return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://legacy-late-case.json"),"authentic earned late chapter record")
 var old=s.g.duplicate(true)
 ck(s.g.ordinaryHours.phase=="idle" and s.g.alderBasin.phase=="closed" and s.g.deadAirChapter.relay.phase=="closed","legacy case predates Mandatory Ordinary Hours and actually filed Relay 06")
 app.start_case();await process_frame
 app.show_journal();await process_frame
 var row=app.layer.find_child("OrdinaryHoursAssignment",true,false)
 var main=app.layer.find_child("CurrentContinuation",true,false)
 ck("OPTIONAL" in line_text(row) and "assignment folder" in line_text(row).to_lower(),"unvisited earlier interlude presented as optional, never falsely filed")
 ck(main!=null and main.get_index()==0 and "DEAD AIR / THE LAST CALLER" in line_text(main) and "warning delivered" in line_text(main).to_lower(),"filed late chapter journal entry and current objective promoted")
 ck(s.g==old,"journal cannot mutate any story receipts")
 await capture("legacy-late-chapter-journal")
 app.close_panel()
 # Actual return point is reachable from the earned Broadcast Ridge fixture.
 s.set_ecology_enabled(false)
 var pts=s.field_points().filter(func(p):return p.id=="chapter2-return")
 ck(not pts.is_empty(),"native return point available")
 if not pts.is_empty():
  var p=pts[0];var route=s.route(Vector2i(p.x,p.y))
  for d in route.steps:s.step(d.x,d.y)
  var result=s.chapter2_action("chapter2-return","return","user://late-ridge-return.json")
  ck(result.ok and s.g.map=="operations","native chapter return to Directorate")
  app.start_case();await process_frame
  ck("Relay 06 resolved" in app.current_field_objective() and not "return to the Directorate" in app.current_field_objective(),"Directorate HUD recognizes resolved most recent case and actual current location")
  await capture("legacy-late-chapter-directorate")
  ck(s.field_objectives().all(func(o):return o.get("id")!="ordinary-start" or o.get("optional",false)),"older unvisited interlude no longer overrides mandatory guide")
  ck(s.g.ordinaryHours.phase=="idle" and s.next_chapter_available("ordinary"),"optional original story remains accessible without fabricated completion")
 ck(s.load_case("user://fabula-optional-complete.json"),"actual returning prologue fixture")
 app.start_case();await process_frame
 app.show_journal();await process_frame
 row=app.layer.find_child("OrdinaryHoursAssignment",true,false)
 ck(row!=null and "DIRECTORATE ASSIGNMENT" in line_text(row) and row.get_index()==0,"fresh prologue continuation remains primary")
 ck("Ordinary Hours" in app.current_field_objective(),"fresh HUD still guides the real next chapter")
 ck("FOLLOW-UP CASE" in line_text(app.layer.find_child("AlderAssignment",true,false)),"later assignment distinguished from immediate mandatory objective")
 await capture("fresh-ordinary-hours-journal")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("CONTINUATION JOURNAL ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
