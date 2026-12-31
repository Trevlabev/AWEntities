extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for d in r.steps:
    if not s.step(d.x,d.y):return false
   return s.nearby(id)
 return false
func door(s,to:String)->bool:
 for p in s.map_data().doors:
  if p.to==to and s.door_open(p):
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for d in r.steps:
    if not s.step(d.x,d.y):return false
   return s.g.map==to
 return false
func spawn(s)->Dictionary:
 var move=Vector2i.ZERO
 for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
  if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():move=d;break
 if move==Vector2i.ZERO:return {}
 for i in range(240):
  var p=s.habitat_point()
  if not p.is_empty():return p
  if not s.step(move.x,move.y):break
  move=-move
 return s.habitat_point()
func _initialize():call_deferred("run")
func run():
 var fixtures={"alder_trail":"alder-address-after.json","relay_approach":"memetic-approach-before.json","relay_woods":"memetic-woods-before.json","relay_archive":"memetic-archive-before.json","relay_assembly":"memetic-assembly-before.json"}
 for map in fixtures:
  var s=S.new();ck(s.load_case("user://"+fixtures[map]),"earned "+map+" fixture")
  if map=="alder_trail":
   s.set_ecology_enabled(false)
   ck(go(s,"alder-theo") and s.alder_action("alder-theo","compare","user://habitat-trail-entry.json").ok and door(s,"alder_trail"),"physically reach new trail from actual town evidence")
  ck(s.g.map==map,"actual region "+map)
  s.recover() # Isolated qualification of spawn policy; no fabricated species or XP.
  ck(s.set_ecology_enabled(true),"enable native ecology")
  var profile=s.active_habitat_profile(map)
  ck(profile.entries.size()>=3,"native region-specific available roster")
  ck(not profile.entries.any(func(x):return x.species in ["AWE-099","AWE-100"]),"post-Relay species remain gated")
  var p=spawn(s)
  ck(not p.is_empty(),"native specimen appears from actual walking")
  if p.is_empty():continue
  var expected=profile.entries.filter(func(x):return x.species==p.entity)
  ck(expected.size()==1 and s.field_encounter_level(p)==int(expected[0].level),"native authored regional encounter level")
  ck(s.valid_cell(Vector2i(p.x,p.y),s.map_data()) and s.door_at(Vector2i(p.x,p.y)).is_empty(),"spawn on real safe cell")
  ck(s.save_case("user://habitat-"+map+".json"),"actual spawn persists")
  var restored=S.new();ck(restored.load_case("user://habitat-"+map+".json") and restored.habitat_point()==p,"same visible specimen restored")
  # Advance the actual route and let the persisted resident patrol or contact.
  for i in range(100):
   if s.g.battle!=null:break
   var q=s.habitat_point()
   if q.is_empty():break
   if s.nearby(q.id):s.read_field_phenomenon(q.id);s.interact(q.id);break
   var route=s.route(Vector2i(q.x,q.y))
   if route.is_empty() or route.steps.is_empty():break
   var step=route.steps[0];s.step(step.x,step.y)
  ck(s.g.battle!=null and s.g.battle.enemy.id==p.entity,"actual wild encounter through native contact")
  if s.g.battle!=null:
   var result=s.action("retreat","",0.0)
   ck(result.get("ok",false) and s.g.battle==null,"wild contact can retreat without story mutation")
 var n=S.new()
 ck(not n.habitats.has("relay_interior") and not n.habitats.has("relay_gorge"),"critical bridge and boss locus deliberately spawn-free")
 print("CHAPTER HABITATS ",checks-failures,"/",checks)
 quit(int(failures>0))
