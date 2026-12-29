extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func walk(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func approach_roaming(s,id:String)->bool:
 # Replan after each committed step: a habitat target is no longer stationary.
 for attempt in range(60):
  if s.g.battle!=null:return false
  if s.nearby(id):return true
  var p=s.habitat_point()
  if p.is_empty() or p.id!=id:return false
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty() or route.steps.is_empty():return false
  var d=route.steps[0]
  if not s.point_at(s.position()+d).is_empty():return false
  if not s.step(d.x,d.y):return false
 return false
func spawn_by_walking(s)->Dictionary:
 for i in range(95):
  if not s.habitat_point().is_empty():return s.habitat_point()
  for d in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if i%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
   var pos=s.position()+d
   if s.door_at(pos).is_empty() and s.point_at(pos).is_empty() and s.valid_cell(pos,s.map_data()) and s.step(d.x,d.y):break
 return {}
func run():
 var folder=OS.get_environment("HABITAT_FIXTURES")
 if folder.is_empty():folder="/tmp/awe-p6/data/godot/app_userdata/AWEntities- IRREGULAR"
 var paths={"road":"habitat-road-entry","clearing":"habitat-road-entry","astral":"return-before-fold","dark_street":"return-street-upgrade","dark_underpass":"return-underpass-bridge"}
 var procedures={"AWE-010":[["Reconcile"],"Material"],"AWE-013":[[],"Material"],"AWE-028":[[],"Standard"],"AWE-037":[["Disrupt"],"Isolation"],"AWE-014":[["Disrupt"],"Material"],"AWE-109":[["Observe","Scan Field"],"Dimensional"],"AWE-016":[["Reconcile"],"Standard"],"AWE-085":[["Guard"],"Standard"],"AWE-093":[["Guard"],"Standard"],"AWE-083":[["Reconcile","Disrupt"],"Isolation"],"AWE-084":[["Guard","Reconcile","Disrupt"],"Isolation"]}
 for map_id in paths:
  var base=State.new()
  ck(base.load_case(folder+"/"+paths[map_id]+".json"),"actual reviewed fixture "+map_id)
  if map_id=="clearing":
   base.set_ecology_enabled(false)
   ck(walk(base,Vector2i(10,2)) and base.g.map=="clearing","actual woodland doorway")
   base.set_ecology_enabled(true)
  ck(base.g.map==map_id,"actual region "+map_id)
  if base.g.map!=map_id:continue
  # Existing progress preserved; controlled random seed explores all outcomes.
  var saved=base.g.duplicate(true);var seen={}
  for seed in range(2,300):
   if seen.size()==base.habitats[map_id].entries.size():break
   var s=State.new();s.g=saved.duplicate(true);s.g.ecology=State.Ecology.fresh(seed)
   var point=spawn_by_walking(s)
   if point.is_empty() or seen.has(point.entity):continue
   var id=str(point.entity)
   if not approach_roaming(s,str(point.id)):continue
   seen[id]=true
   ck(ResourceLoader.exists("res://assets/sprites/"+id+"-front.png") and ResourceLoader.exists("res://assets/sprites/"+id+"-back.png"),"front/rear assets "+id)
   ck(s.field_phenomena.has(id),"authored field reading "+id)
   ck(s.nearby(point.id),"reachable roaming habitat point "+id)
   ck(s.read_field_phenomenon(point.id).get("ok",false),"native observation "+id)
   ck(s.save_case("user://actual-habitat-"+map_id+"-"+id+".json"),"save field before actual battle "+id)
   ck(s.interact(point.id).get("kind","")=="battle" and s.g.battle.enemy.id==id,"native encounter "+id)
   if s.g.battle==null:continue
   ck(State.Phenomena.id(s.g.battle)==id,"specific native phenotype "+id)
   for move in procedures[id][0]:
    ck(s.action("move",move).get("ok",false),"meaningful procedure "+id+" "+move)
   var anchor=procedures[id][1]
   ck(s.g.battle!=null and s.bind_chance(anchor)==1.0,"specific relationship ready "+id)
   # Verify an actual successful capture where the genuine fixture still has the anchor.
   if s.g.battle!=null and s.g.anchors[anchor]>0:
    var outcome=s.action("bind",anchor,.999)
    ck(outcome.get("bound",false),"successful actual capture "+id)
    ck((s.g.party+s.g.reserve).any(func(u):return u.id==id),"registered specimen "+id)
    ck(s.save_case("user://bound-"+map_id+"-"+id+".json"),"durable bound specimen "+id)
   print("PASS SPECIES "+map_id+" "+id+" via seed "+str(seed))
  ck(seen.size()==base.habitats[map_id].entries.size(),"all weighted entries actually encountered "+map_id)
 print("HABITAT SPECIES "+str(checks)+" FAILURES "+str(fails));quit(1 if fails>0 else 0)
