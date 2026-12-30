extends SceneTree
const S=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var s=S.new();var dir=OS.get_environment("AWE_105_FIXTURES");assert(s.load_case(dir+"/return-underpass-bridge.json"))
 var original=s.g.duplicate(true)
 var found=false
 for seed in range(1,100):
  s.g=original.duplicate(true);s.g.ecology=S.Ecology.fresh(seed)
  for i in range(110):
   if not s.habitat_point().is_empty():break
   for d in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if i%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
    var n=s.position()+d
    if s.door_at(n).is_empty() and s.point_at(n).is_empty() and s.valid_cell(n,s.map_data()) and s.step(d.x,d.y):break
  var p=s.habitat_point()
  if p.is_empty() or p.entity!="AWE-084":continue
  for i in range(70):
   if s.g.battle!=null or s.nearby(p.id):break
   p=s.habitat_point()
   if p.is_empty():break
   var route=s.route(Vector2i(p.x,p.y))
   if route.is_empty() or route.steps.is_empty():break
   var d=route.steps[0]
   if not s.step(d.x,d.y):break
  if p.is_empty() or not s.nearby(p.id) or s.g.battle!=null:continue
  var predicted=s.field_encounter_level(p);assert(predicted==12)
  assert(s.save_case("user://actual-habitat-dark_underpass-AWE-084.json"))
  assert(s.interact(p.id).get("kind","")=="battle")
  assert(s.g.battle.enemy.level==12 and s.g.battle.habitat_spawn.species=="AWE-084")
  print("ACTUAL BLACKWICK VIA SEED ",seed," level ",s.g.battle.enemy.level," HP ",s.g.battle.enemy.maxHp)
  assert(s.save_case("user://actual-blackwick-active.json"))
  found=true;break
 print("QUALIFIED EXPLICIT HABITAT ",found);quit(0 if found else 1)
