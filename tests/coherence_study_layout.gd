extends SceneTree
const StudyPanel=preload("res://coherence/PARADOX/runtime/AnomalyPanel.gd")
func _initialize():call_deferred("run")
func run():
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://coherence/PARADOX/runtime/puzzles.json"));var checks=0
 for puzzle in data:
  var panel=StudyPanel.new();root.add_child(panel);panel.configure(puzzle);await process_frame;await process_frame
  var brief=panel.get_child(3)
  assert(brief is Label and brief.size.x<=412.5 and brief.get_line_count()<=3 and brief.get_visible_line_count()==brief.get_line_count() and brief.size.y<=48.5, "%s %s lines %d/%d"%[puzzle.id,str(brief.size),brief.get_visible_line_count(),brief.get_line_count()]);checks+=1
  for b in panel.find_children("*","Button",true,false):assert(b.position.y+b.size.y<=264.1,"Control bounds "+puzzle.id+" "+b.text+" "+str(b.size));checks+=1
  panel.queue_free();await process_frame
 print("ALL ",checks," FIELD STUDY LAYOUT CHECKS PASS");quit()
