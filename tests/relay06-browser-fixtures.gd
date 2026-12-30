extends SceneTree
const State=preload("res://scripts/State.gd")
func go(s:State,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return true
func point(s:State,id:String)->bool:
 for p in s.field_points():
  if p.id==id:return go(s,Vector2i(p.x,p.y)) and s.nearby(id)
 return false
func _initialize():
 var s=State.new()
 assert(s.load_case("user://browser-alder-style.json"))
 assert(point(s,"alder-resident"))
 assert(s.save_case("user://browser-alder-elsie.json"))
 assert(s.load_case("user://episode-zero-post.json"))
 assert(point(s,"story-caseboard"))
 assert(s.save_case("user://browser-pre-credits.json"))
 assert(s.load_case("user://relay06-ui.json"))
 assert(s.g.map=="switchback_village")
 assert(point(s,"chapter2-relay-lena"))
 assert(s.save_case("user://browser-switchback.json"))
 assert(s.load_case("user://relay06-qa.json"))
 assert(s.action("retreat","",0).ok)
 assert(s.save_case("user://browser-relay-approach.json"))
 print("4 earned browser checkpoints created")
 quit()
