extends SceneTree
func _initialize():call_deferred("run")
func run():
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://coherence/PARADOX/runtime/puzzles.json"));var checks=0
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame;app.reduced_scene_motion=true
 for puzzle in data:
  app.show_live_optional_study(str(puzzle.point),puzzle);await process_frame;await process_frame
  var brief=app.layer.get_node("PhysicalStudyBrief");var panel=app.layer.get_node("LiveParadoxInstrument")
  assert(brief is Label and brief.size.x<=452.5 and brief.get_line_count()<=3 and brief.get_visible_line_count()==brief.get_line_count() and brief.size.y<=34.5,"%s %s lines %d/%d"%[puzzle.id,str(brief.size),brief.get_visible_line_count(),brief.get_line_count()]);checks+=1
  assert(panel.ready_model and panel.controls.size()==puzzle.actions.size()+3,"actual modeled controls "+puzzle.id);checks+=1
  for n in panel.controls:
   var p=panel.part_point(n)
   assert(Rect2(Vector2.ZERO,panel.size).has_point(p),"physical control bounds "+puzzle.id+" "+n+" "+str(p));checks+=1
  app.close_panel();await process_frame
 print("ALL ",checks," PHYSICAL FIELD STUDY LAYOUT CHECKS PASS");quit()
