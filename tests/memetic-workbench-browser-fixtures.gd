extends SceneTree
const S=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 for mode in ["woods","studio","archive","chamber"]:
  var s=S.new()
  if not s.load_case("user://memetic-"+mode+"-before.json"):quit(1);return
  s.set_ecology_enabled(false)
  var row=S.DeadAirChapter.Domain.spec_for_map(s.g.map)
  var target=row.points[2] if mode in ["woods","studio"] else row.points[0]
  var p=s.field_points().filter(func(q):return q.id==target)
  if p.is_empty():quit(2);return
  var route=s.route(Vector2i(p[0].x,p[0].y))
  for delta in route.steps:
   if not s.step(delta.x,delta.y):quit(3);return
  if not s.nearby(target) or not s.save_case("user://152-workbench-"+mode+".json"):quit(4);return
  print("Earned visual fixture ",mode," ",target)
 quit(0)
