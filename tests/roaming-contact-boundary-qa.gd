extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("FIELD110")) and s.g.map=="hall" and s.set_ecology_enabled(true),"earned hall record with living manifestations enabled")
 for i in range(60):
  if s.nearby("wild22"):break
  var p=s.field_points().filter(func(x):return x.id=="wild22")[0];var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty() or route.steps.is_empty():break
  var d=route.steps[0]
  if not s.step(d.x,d.y):break
 ck(s.nearby("wild22"),"legal path to mobile entity")
 var p=s.field_points().filter(func(x):return x.id=="wild22")[0];var start=s.position();var target=Vector2i(p.x,p.y);var move=target-start
 ck(s.step(move.x,move.y) and s.g.battle!=null and s.g.battle.enemy.id=="AWE-022","collision still initiates actual encounter")
 ck(s.position()==start and s.position()!=target,"recruit stops at encounter boundary, not inside specimen")
 ck(s.save_case("user://contact-boundary-battle.json"),"active collision encounter persists")
 var t=State.new();ck(t.load_case("user://contact-boundary-battle.json") and t.position()==start,"active battle reload preserves safe side of boundary")
 ck(t.action("retreat").ok and t.g.battle==null and t.position()==start,"withdraw returns to original legal cell")
 ck(t.field_points().any(func(x):return x.id=="wild22") and t.point_at(t.position()).get("kind","")!="wild","living creature remains distinct and party does not overlap")
 var legacy=State.new();ck(legacy.load_case(OS.get_environment("LEGACY_CONTACT")) and legacy.position()==target and legacy.g.battle!=null,"load genuine pre-fix collision battle record")
 ck(legacy.action("retreat").ok and legacy.position()!=target and legacy.point_at(legacy.position()).is_empty(),"withdrawing from legacy active overlap recovers a legal unoccupied cell")
 print("CONTACT BOUNDARY ",checks," checks / ",failures," failures");quit(1 if failures else 0)
