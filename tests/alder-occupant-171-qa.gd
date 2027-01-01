extends SceneTree
const S=preload("res://scripts/State.gd")
var failures=0
var checks=0
func ck(p:bool,msg:String):
 checks+=1
 if p:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.load_case("user://alder-guardian-ready.json"),"genuine 0.170 orchard decision survives upgrade")
 if s.g.map!="alder_habitat":quit(1);return
 var residents=s.field_points().filter(func(p):return p.kind=="wild").map(func(p):return p.entity)
 ck(not residents.has("AWE-013") and not residents.has("AWE-022") and not residents.has("AWE-023"),"no recycled motel/road species in orchard")
 ck(residents.has("AWE-067") and residents.has("AWE-069"),"two original local families have actual roaming encounters")
 var trail=s.habitats.alder_trail.entries.filter(func(e):return e.status=="eligible").map(func(e):return e.species)
 ck(trail.has("AWE-067") and trail.has("AWE-069") and trail.has("AWE-068") and not trail.has("AWE-022") and not trail.has("AWE-013"),"native trail habitat has unique ecology")
 ck(s.data.family_progression.has("FAM-024") and s.data.family_progression.has("FAM-025"),"local families have native evolution profiles")
 for id in ["AWE-067","AWE-068","AWE-069","AWE-070"]:
  ck(ResourceLoader.exists("res://assets/sprites/"+id+"-front.png") and ResourceLoader.exists("res://assets/sprites/"+id+"-back.png"),"battle sprite family "+id)
 var pts=s.field_points().filter(func(p):return p.id=="alder-guardian")
 ck(pts.size()==1 and pts[0].asset=="occupant/phase-1","boss has separate actual field art")
 var p=pts[0];var route=s.route(Vector2i(p.x,p.y))
 for d in route.steps:ck(s.step(d.x,d.y),"actual walk toward anomaly")
 var result=s.alder_action("alder-guardian","battle","user://alder-new-171.json")
 ck(result.ok and s.g.battle!=null and s.g.battle.enemy.id=="unique-occupant","Alder culmination admits unique boss")
 if s.g.battle==null or s.g.battle.enemy.id!="unique-occupant":quit(1);return
 ck(s.g.battle.phase_cap==3 and s.g.battle.phase==1,"three distinct state-owned phases")
 ck(not s.bind_details("Standard").can_attempt,"unique manifestation cannot enter owned roster")
 var mid=S.new();ck(mid.load_case("user://alder-new-171.json") and mid.g.battle.enemy.id=="unique-occupant","exact new unique battle save/reload")
 ck(s.action("retreat").ok and s.g.alderBasin.phase=="surveying","withdrawal remains legal, evidence preserved")
 ck(s.alder_action("alder-guardian","battle","user://alder-new-171.json").ok,"retry allowed in place")
 var phases=[1];var count=0
 while s.g.battle!=null and count<80:
  count+=1
  var u=s.g.party[int(s.g.active)]
  var attacks=s.battle_techniques(u).filter(func(n):return s.move_details(n).get("allowed",false) and int(s.data.moves[n].power)>0)
  if attacks.is_empty():break
  attacks.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
  var r=s.action("move",attacks[0],0.0)
  if not r.get("ok",false):break
  if s.g.battle!=null and not phases.has(s.g.battle.phase):phases.append(s.g.battle.phase)
  if s.g.battle!=null:ck(s.save_case("user://alder-occupant-mid.json"),"committed turn serializes")
 ck(phases==[1,2,3],"full encounter exposes all three forms")
 ck(s.g.battle==null and s.g.alderBasin.phase=="resolved" and s.g.alderBasin.disposition=="stabilized","native victory files local outcome")
 ck(not s.g.research.has("unique-occupant"),"no invented bindable registry or research ID")
 print("ALDER 171 CHECKS "+str(checks)+" FAILURES "+str(failures));quit(1 if failures else 0)
