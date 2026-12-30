extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:failures+=1;push_error(why)
func _initialize():call_deferred("run")
func pos(s,id:String)->Vector2i:
 for p in s.field_points():
  if p.id==id:return Vector2i(p.x,p.y)
 return Vector2i(-1,-1)
func staff(s)->Array:
 return s.field_points().filter(func(p):return p.get("staff",false))
func walk_to(s,id:String)->bool:
 var r=s.route(pos(s,id))
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return s.nearby(id)
func verify_cells(s):
 var seen:Dictionary={}
 for p in s.field_points():
  var cell=Vector2i(p.x,p.y)
  if p.get("staff",false):
   ck(s.valid_cell(cell,s.map_data()) and s.door_at(cell).is_empty(),"staff on walkable non-door cell "+p.id)
   ck(not seen.has(cell) and s.field_points().filter(func(row):return Vector2i(row.x,row.y)==cell).size()==1,"unique contact cell "+p.id)
  seen[cell]=p.id
func run():
 var s=State.new()
 ck(s.has_method("patrol_staff_idle"),"native State owns optional staff movement")
 if not s.has_method("patrol_staff_idle"):quit(1);return
 s.set_ecology_enabled(false)
 var initial=s.g.duplicate(true)
 var register=pos(s,"register")
 var first=pos(s,"personnel-staff-one")
 var second=pos(s,"personnel-staff-two")
 ck(first==Vector2i(2,8) and second==Vector2i(4,8),"initial intake personnel start at established positions")
 ck(s.patrol_staff_idle(1),"personnel move before deployment with wild ecology disabled")
 ck(pos(s,"personnel-staff-one")!=first or pos(s,"personnel-staff-two")!=second,"physical positions change rather than just glancing")
 ck(s.g==initial,"ambient movement does not write canonical case state")
 ck(register==pos(s,"register"),"mandatory Mercer contact never moves")
 verify_cells(s)
 var id="personnel-staff-one"
 ck(walk_to(s,id),"ordinary native route reaches actual moving contact")
 var frozen=pos(s,id)
 for tick in range(3,11):s.patrol_staff_idle(tick)
 ck(pos(s,id)==frozen,"staff stays put when recruit is near")
 var r=s.interact(id)
 ck(r.get("pages",[]).size()>0,"authored staff conversation reachable at projected position")
 ck(staff(s).all(func(p):return not str(p.get("duty","")).is_empty()),"every live staff member has a defined duty")
 var original=s.g.duplicate(true)
 ck(s.save_case("user://107-staff-current.json"),"save while staff routines active")
 var restored=State.new()
 ck(restored.load_case("user://107-staff-current.json"),"restored save with no new required fields")
 var saved=FileAccess.get_file_as_string("user://107-staff-current.json")
 ck(saved==JSON.stringify({"native_version":1,"case":original}) and not restored.g.has("staff_runtime"),"saved bytes contain exactly the canonical case, no runtime staff positions")
 ck(restored.position()==s.position() and restored.g.flags==s.g.flags and restored.g.visited==s.g.visited,"reload preserves player position, flags, and visited maps")
 ck(pos(restored,"personnel-staff-one")==first,"ambient position resets on restore from actual stage")
 var base=OS.get_environment("BASE_106")
 ck(s.load_case(base+"/fabula-optional-lab.json"),"earned laboratory training checkpoint")
 ck(s.g.map=="lab" and not s.flag("deployed"),"lab routine does not require deployment")
 s.set_ecology_enabled(false)
 var before_lab=s.g.duplicate(true)
 var changes={}
 for tick in range(1,14):
  var prior={}
  for p in staff(s):prior[p.id]=Vector2i(p.x,p.y)
  s.patrol_staff_idle(tick)
  for p in staff(s):
   if prior[p.id]!=Vector2i(p.x,p.y):changes[p.id]=true
 verify_cells(s)
 ck(changes.has("research-staff-one") and changes.has("research-staff-two"),"both research staff walk real unobstructed paths")
 ck(s.g==before_lab,"laboratory routines never advance training or the case")
 var across=s.route(Vector2i(6,6))
 ck(not across.is_empty(),"ordinary walk toward the west side of the lab")
 for d in across.get("steps",[]):ck(s.step(d.x,d.y),"walk actual westbound lab step")
 var maintenance={}
 for tick in range(1,21):
  var prior={}
  for p in staff(s):prior[p.id]=Vector2i(p.x,p.y)
  s.patrol_staff_idle(tick)
  for p in staff(s):
   if p.id.begins_with("maintenance") and prior[p.id]!=Vector2i(p.x,p.y):maintenance[p.id]=true
 ck(maintenance.size()==2,"both maintenance staff walk when player is not in their way")
 verify_cells(s)
 ck(s.load_case(base+"/return-switch-offer.json"),"earned Astral return checkpoint")
 if s.g.map=="lab" and bool(s.g.returnSpine.returned):
  verify_cells(s)
  ck(pos(s,"research-staff-one").x>=11,"researcher relocated beside active return instruments")
  ck(pos(s,"research-staff-two").x>=11,"second researcher relocated beside active return instruments")
  ck(walk_to(s,"research-staff-two"),"native route reaches relocated researcher")
  r=s.interact("research-staff-two")
  ck(r.get("pages",[]).any(func(p):return "distance" in str(p.text)),"same authorized Astral return context available")
 else:ck(false,"Astral return lab state was not loaded")
 ck(s.load_case(base+"/fabula-optional-complete.json"),"earned completed case")
 ck(s.g.map=="operations","completed case at operations")
 verify_cells(s)
 ck(staff(s).any(func(p):return "June" in str(p.duty)),"reunion changes actual duties")
 var operations={}
 for tick in range(1,20):
  var prior={}
  for p in staff(s):prior[p.id]=Vector2i(p.x,p.y)
  s.patrol_staff_idle(tick)
  for p in staff(s):
   if prior[p.id]!=Vector2i(p.x,p.y):operations[p.id]=true
 ck(operations.size()==2,"both operations staff continue purposeful routines after reunion")
 verify_cells(s)
 ck(walk_to(s,"operations-staff-one"),"reunion operations staff reachable")
 r=s.interact("operations-staff-one")
 ck(r.get("pages",[]).any(func(p):return "June's back" in str(p.text)),"original reunion dialogue preserved")
 print("DIRECTORATE LIFE ",checks," checks / ",failures," failures")
 quit(0 if failures==0 else 1)
