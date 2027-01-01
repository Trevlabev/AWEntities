extends SceneTree
const S=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func door(s,to:String)->bool:
 for p in s.map_data().doors:
  if p.to==to and s.door_open(p):
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for d in r.steps:
    if not s.step(d.x,d.y):return false
   return s.g.map==to
 return false
func run():
 var s=S.new()
 assert(s.load_case("user://locus-earned.json"))
 s.set_ecology_enabled(false)
 for m in ["relay_interior","relay06_threshold","relay_assembly"]:assert(door(s,m))
 s.set_ecology_enabled(true)
 var delta=Vector2i.ZERO
 for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT]:
  if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():delta=d;break
 assert(delta!=Vector2i.ZERO)
 for i in range(2000):
  if s.g.battle!=null:
   s.action("retreat","",0.0)
  var p=s.habitat_point()
  if not p.is_empty() and p.entity in ["AWE-063","AWE-038"]:
   for j in range(100):
    p=s.habitat_point()
    if p.is_empty():break
    if s.nearby(p.id):
     assert(s.read_field_phenomenon(p.id).ok)
     assert(s.save_case("user://legacy-deadair-sight.json"))
     assert(s.interact(p.id).kind=="battle")
     assert(s.save_case("user://legacy-deadair-battle.json"))
     print("Earned 0.171 deprecated resident: ",p.entity)
     quit(0);return
    var route=s.route(Vector2i(p.x,p.y))
    if route.is_empty() or route.steps.is_empty():break
    var step=route.steps[0];s.step(step.x,step.y)
  elif not p.is_empty():
   # Resolve through ordinary native contact; don't force the random generator.
   for j in range(100):
    p=s.habitat_point()
    if p.is_empty() or s.g.battle!=null:break
    if s.nearby(p.id):s.interact(p.id);break
    var route=s.route(Vector2i(p.x,p.y))
    if route.is_empty() or route.steps.is_empty():break
    var step=route.steps[0];s.step(step.x,step.y)
   if s.g.battle!=null:s.action("retreat","",0.0)
  else:
   var found=false
   for d in [delta,-delta,Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
    if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():s.step(d.x,d.y);delta=-d;found=true;break
   if not found:break
 print("No eligible legacy sight generated");quit(1)
