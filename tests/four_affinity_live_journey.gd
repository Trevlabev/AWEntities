extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,label:String)->bool:
 checks+=1
 if not ok:failures+=1;push_error(label)
 else:print("PASS "+label)
 return ok
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 for i in range(150):
  var r=s.route(target)
  if r.is_empty():return false
  if r.steps.is_empty():return true
  var d=r.steps[0]
  var current=s.g.map
  if not s.step(d.x,d.y):return false
  if s.g.map!=current:return true
  if s.g.battle!=null:return false
 return false
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func find_specimen(s,id:String)->bool:
 for i in range(160):
  var p=s.habitat_point()
  if not p.is_empty() and s.nearby(p.id):return p.entity==id
  if s.g.battle!=null:
   if not s.action("retreat").get("ok",false):return false
   continue
  if not p.is_empty():
   var r=s.route(Vector2i(p.x,p.y))
   if not r.is_empty() and not r.steps.is_empty():
    var d=r.steps[0]
    if s.step(d.x,d.y):continue
  for d in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if i%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
   var q=s.position()+d
   if s.valid_cell(q,s.map_data()) and s.door_at(q).is_empty() and s.point_at(q).is_empty():
    if s.step(d.x,d.y):break
 return false
func run():
 for row in [
  ["AWE-031","chapter-before-thirteen.json",["motel","office","reservoir"],["Guard"]],
  ["AWE-043","chapter-before-thirteen.json",["motel","road","clearing","relay","listening_gorge"],["Guard"]],
  ["AWE-049","return-archive-before.json",[],["Reconcile","Reconcile"]],
  ["AWE-055","return-signal-before.json",[],["Reconcile","Disrupt"]]
 ]:
  var id:String=row[0];var s=State.new()
  if not ck(s.load_case("user://"+row[1]),id+" restores real campaign checkpoint"):continue
  s.set_ecology_enabled(false)
  for mp in row[2]:
   if mp=="listening_gorge":ck(not look(s,"lastcall-merrin").is_empty() and s.flag("lastCallAccepted"),"actual gorge access case")
   if not ck(door(s,mp),id+" real doorway "+mp):break
  s.set_ecology_enabled(true)
  if not ck(find_specimen(s,id),id+" actual native roaming spawn reached through movement"):continue
  var p=s.habitat_point();var serial=p.id
  ck(s.save_case("user://four-affinity-field-"+id+".json"),id+" valid field checkpoint")
  var read=s.read_field_phenomenon(p.id)
  ck(read.get("ok",false) and s.g.research[id].proof.field_observation,id+" actual observable field reading")
  ck(s.interact(p.id).get("kind","")=="battle",id+" actual encounter begins")
  ck(s.g.battle!=null and s.g.battle.enemy.id==id and s.g.battle.habitat_spawn.species==id and s.habitat_point().is_empty(),id+" correct encounter and consumption")
  if s.g.battle==null:continue
  ck(s.save_case("user://four-affinity-battle-"+id+".json"),id+" checkpoint actual battle")
  for move in row[3]:
   ck(s.action("move",move).get("ok",false),id+" actual "+move)
   if s.g.battle==null:break
  if not ck(s.g.battle!=null and s.bind_chance("Standard")==1.0,id+" correct binding forecast"):continue
  var result=s.action("bind","Standard",.999)
  if not ck(result.get("bound",false),id+" acquired through encounter"):continue
  ck(s.habitat_point().is_empty(),id+" captured individual no longer on map")
  var owned=s.g.party.filter(func(u):return u.id==id)
  ck(owned.size()==1,id+" acquired exactly one specimen")
  ck(s.save_case("user://four-affinity-bound-"+id+".json"),id+" persists validated save")
  var restore=State.new();ck(restore.load_case("user://four-affinity-bound-"+id+".json") and restore.g.party.any(func(u):return u.id==id and u.specimen_id==owned[0].specimen_id),id+" exact identity restored")
 print("LIVE FOUR AFFINITIES ",checks," checks; ",failures," failures");quit(1 if failures else 0)
