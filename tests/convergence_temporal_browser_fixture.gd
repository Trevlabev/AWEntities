extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
 var s=State.new()
 assert(s.load_case(OS.get_environment("RECORD_BEFORE")))
 assert(s.g.map=="operations" and s.g.liminalChapter.debrief and not s.g.returnSpine.future)
 var p=s.field_points().filter(func(n):return n.id=="story-caseboard")[0]
 var route=s.route(Vector2i(p.x,p.y))
 for d in route.steps:assert(s.step(d.x,d.y))
 assert(s.nearby("story-caseboard"))
 assert(s.save_case(OS.get_environment("BROWSER_FIXTURE")))
 print("Earned record approach ",s.g.map," ",s.g.x,",",s.g.y)
 quit()
