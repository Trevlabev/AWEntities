extends SceneTree
const State=preload("res://scripts/State.gd")
const POINT="research-packet-office-room-thirteen"
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var a=s.field_points().filter(func(p):return p.id==id)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.nearby(id)
func look(s,id:String)->Dictionary:return s.interact(id) if near(s,id) else {}
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to==target:return go(s,Vector2i(d.x,d.y)) and s.g.map==target
 return false
func recover(s)->bool:
 var points=s.field_points().filter(func(p):return p.id==POINT)
 ck(points.size()==1 and points[0].get("surface","")=="Point_key-staff-ledger","file on existing authored ledger")
 if points.is_empty():return false
 var before=s.g.party.duplicate(true);var research=s.g.research.duplicate(true)
 var r=look(s,POINT)
 ck(r.get("kind","")=="researchPacket" and r.ids==["AWE-129"],"actual optional packet recovered")
 ck(s.g.party==before and s.g.research==research,"file alone never manufactures a binding")
 ck(s.field_points().all(func(p):return p.id!=POINT),"collected packet no longer clutters office")
 return r.get("kind","")=="researchPacket"
func run():
 var early=State.new()
 ck(early.load_case("user://chapter-before-thirteen.json"),"actual doorway discovered, before carrier")
 early.set_ecology_enabled(false)
 ck(door(early,"motel") and door(early,"office"),"ordinary route to back-office ledger")
 if early.g.map=="office" and near(early,POINT):
  early.save_case("user://room-thirteen-ledger-before.json")
 if early.g.map=="office" and recover(early):
  var restricted=early.dossier_record("AWE-129")
  ck(restricted.recovered and restricted.classification_only and not restricted.registered and restricted.passages.any(func(p):return p.redacted),"restricted architecture before disposition")
  ck(early.save_case("user://room-thirteen-dossier-before.json"),"recover before registration")
  var re=State.new();ck(re.load_case("user://room-thirteen-dossier-before.json") and re.dossier_record("AWE-129")==restricted,"exact pre-disposition record persists")
 for choice in ["protect","monitor","secure"]:
  var s=State.new()
  ck(s.load_case("user://return-carrier-field-AWE-004.json"),"actual earned carrier case "+choice)
  s.set_ecology_enabled(false)
  for a in ["letter","recording","refuge"]:ck(s.carrier_field_action(a).ok,"actual carrier operation "+a)
  look(s,"resolve")
  ck(s.resolve(choice),"actual native disposition "+choice)
  var known=s.dossier_record("AWE-129")
  ck(known.registered and not known.recovered and known.classification_only,"site classification does not invent file recovery")
  ck(door(s,"hall") and door(s,"motel") and door(s,"office"),"normal back-office route after resolution "+choice)
  if s.g.map!="office":continue
  var lead=s.dossier_record("AWE-129").recovery_lead
  ck(lead.get("map","")==s.map_data().name and lead.get("context","").contains("ledger"),"visited location provides physical recovery lead")
  ck(s.dossier_record("AWE-147").is_empty(),"no hidden future dossier")
  if not recover(s):continue
  ck(s.dossier_record("AWE-129").recovery_lead.is_empty(),"recovered file removes its hunt lead")
  var record=s.dossier_record("AWE-129")
  ck(record.recovered and record.registered and record.classification_only and record.passages.all(func(p):return not p.redacted),"known architecture declassified after any actual disposition")
  ck(s.g.party.all(func(u):return u.id!="AWE-129") and s.g.reserve.all(func(u):return u.id!="AWE-129"),"never adds an unbindable architectural entity")
  ck(s.save_case("user://room-thirteen-dossier-"+choice+".json"),"save actual file and disposition")
  var restored=State.new();ck(restored.load_case("user://room-thirteen-dossier-"+choice+".json") and restored.dossier_record("AWE-129")==record,"exact file persists")
 print("ROOM THIRTEEN DOSSIER ",checks," / ",failures," failures");quit(int(failures>0))
