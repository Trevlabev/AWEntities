extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
 var s=State.new()
 assert(s.load_case(OS.get_environment("HEART_FIXTURE")))
 assert(s.return_from_heart().ok)
 var p=s.map_data().points.filter(func(n):return n.id=="return-switch")[0]
 var route=s.route(Vector2i(p.x,p.y))
 for d in route.steps:assert(s.step(d.x,d.y))
 assert(s.nearby("return-switch"))
 assert(not s.g.liminalChapter.astral_return)
 assert(s.save_case(OS.get_environment("BROWSER_FIXTURE")))
 print("Earned lab arrival: ",s.g.map," ",s.g.x,",",s.g.y," / ",s.g.dir)
 quit()
