extends SceneTree
const S=preload("res://scripts/State.gd")
func _initialize():
 var s=S.new()
 assert(s.load_case("user://qa-ground-lab.json"))
 var ev=S.Interference.by_id("INT-01")
 var center=S.Interference.center(ev)
 var adjacent=false
 for tick in range(1,20):
  s.patrol_staff_idle(tick)
  if s.field_points().any(func(p):return S.DirectorateStaff.is_staff(str(p.id)) and S.Interference.distance(Vector2i(p.x,p.y),center)==1):
   adjacent=true;break
 assert(adjacent,"ordinary native staff patrol moved researcher adjacent")
 assert(s.step(-1,0),"actual approach step")
 assert(S.Interference.choose(s).get("id","")=="INT-01","nearby researcher must not silently suppress monitor event")
 var before=s.g.duplicate(true)
 var e=s.interference_step("user://lab-patrol-witness.json")
 assert(e.get("id","")=="INT-01","native actual event commits")
 var after=s.g.duplicate(true);before.erase("interference");after.erase("interference");assert(after==before)
 print("SECOND ANGLE PATROL: 5 checks passed; exact adjacent staff witness, normal native commit and no extra gameplay state")
 quit()
