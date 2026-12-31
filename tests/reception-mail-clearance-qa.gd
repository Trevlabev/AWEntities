extends SceneTree
const State=preload("res://scripts/State.gd")
const Staff=preload("res://scripts/DirectorateStaff.gd")
const MAIL="story-quality-misdirected-mail"
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.nearby(id)
 return false
func run():
 var s=State.new();s.set_ecology_enabled(false)
 var mail=Vector2i(2,4)
 ck(go(s,"register"),"ordinary new recruit walks to Mercer")
 s.interact("register");ck(s.register_recruit("Clearance QA").ok,"registered via native admission")
 # Test every declared Nadia waypoint, not just a convenient phase.
 for coord in Staff.runtime_route(s,"personnel-staff-one"):
  var p=Staff.cell(coord);ck(abs(p.x-mail.x)+abs(p.y-mail.y)>=2,"mail and adjacent approach remain physically clear "+str(p))
  ck(Staff.legal_cell(s,p),"staff legal point "+str(p))
 # A normal staff interaction is still possible with the shorter walking circuit.
 ck(go(s,"personnel-staff-one"),"Nadia remains physically reachable")
 var before=s.g.duplicate(true);var d=s.interact("personnel-staff-one")
 ck(d.get("kind","")=="dialogue" and s.g==before,"optional conversation remains read-only")
 ck(go(s,"story-punchclock"),"ordinary route to June's clock")
 s.interact("story-punchclock")
 ck(go(s,MAIL),"ordinary route to actual mail")
 ck(s.adjacent_point().id==MAIL or s.point_at(mail).id==MAIL,"mandatory point retains native pickup")
 var response=s.interact(MAIL)
 ck(not response.is_empty() and s.g.observations.has(MAIL),"real required mail observation commits")
 ck(s.save_case("user://mail-clearance-qa.json"),"actual progressed save persists")
 var reopened=State.new();ck(reopened.load_case("user://mail-clearance-qa.json") and reopened.g.observations.has(MAIL),"completed mail survives reload")
 ck(go(reopened,"personnel-staff-one"),"shorter patrol remains accessible after reload")
 print("RECEPTION MAIL CLEARANCE: ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
