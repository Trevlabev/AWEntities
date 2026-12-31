extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
 else:print("PASS ",msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(int(p.x),int(p.y)))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func action(s,id:String,a:String,path:String)->bool:
 if not go(s,id):ck(false,"reach "+id+" at "+str(s.g.map));return false
 var r=s.alder_action(id,a,path);ck(r.get("ok",false),"native "+id+" / "+a+" "+str(r.get("message","")))
 return r.get("ok",false)
func prepare(s,path:String,order:Array)->bool:
 if not action(s,"alder-assignment","accept",path):return false
 ck(s.g.ordinaryHours.phase=="idle","optional Ordinary Hours does not block chapter")
 if not action(s,"alder-assignment","depart",path):return false
 ck(s.g.map=="alder_square" and s.g.alderBasin.phase=="investigating","ordinary departure enters inhabited village center")
 if not action(s,"alder-square-report","region_record",path):return false
 if not action(s,"alder-square-theo","region_commit",path):return false
 ck(door(s,"alder_town"),"native neighborhood route after county report")
 ck(not s.flag("alderHabitatOpen"),"orchard gate requires evidence and consultation")
 if not go(s,"alder-theo"):return false
 var snapshot=s.g.duplicate(true)
 ck(not s.alder_action("alder-theo","compare",path).get("ok",false) and s.g==snapshot,"cannot infer origin before three records")
 if not action(s,"alder-resident","consent",path):return false
 for id in order:
  if not action(s,id,"record",path):return false
 if not action(s,"alder-theo","compare",path):return false
 ck(s.flag("alderHabitatOpen"),"record comparison opens ecological route")
 ck(door(s,"alder_trail"),"actual woodland trail from town")
 for id in ["alder-trail-a","alder-trail-b"]:
  if not action(s,id,"region_record",path):return false
 if not action(s,"alder-trail-test","region_commit",path):return false
 ck(door(s,"alder_habitat"),"native physical route to orchard")
 ck(go(s,"alder-guardian"),"guardian physically reachable")
 ck(not s.alder_action("alder-guardian","relocate",path).get("ok",false),"no displacement before independent marker")
 if not action(s,"alder-marker","marker",path):return false
 ck(s.save_case("user://alder-witness-before.json"),"earned pre-observation fixture")
 if not action(s,"alder-guardian","observe",path):return false
 if not action(s,"alder-rhea","challenge",path):return false
 ck(s.g.alderBasin.response and s.g.alderBasin.rhea,"Rhea's response grounded in observation")
 ck(s.save_case("user://alder-guardian-ready.json"),"earned guardian decision fixture")
 return true
func run():
 var s=State.new();ck(s.g.alderBasin.phase=="idle" and not State.AlderBasin.gate(s.g) and not s.field_points().any(func(p):return str(p.id).begins_with("alder-")),"new game hides later chapter")
 var fixture="user://fabula-optional-complete.json";var path="user://alder-qa.json"
 if not s.load_case(fixture):ck(false,"load genuinely earned Episode Zero fixture");quit(1);return
 ck(State.AlderBasin.gate(s.g) and s.g.alderBasin.phase=="idle","post-episode original save unlocks without mutation")
 if s.g.map!="operations":
  if s.g.map!="lab" or not door(s,"operations"):ck(false,"reach field operations from fixture");quit(1);return
 if not prepare(s,path,["alder-receipt","alder-current-address","alder-old-address"]):quit(1);return
 var restored=State.new();ck(restored.load_case(path) and restored.g.alderBasin.rhea and restored.g.map=="alder_habitat","observed response roundtrips")
 if not action(restored,"alder-guardian","relocate",path):quit(1);return
 ck(restored.g.alderBasin.disposition=="relocated" and restored.g.battle==null,"noncombat habitat disposition")
 ck(door(restored,"alder_town"),"return through native path")
 var before=int(restored.g.credits)
 if not action(restored,"alder-resident","return",path):quit(1);return
 ck(restored.g.alderBasin.phase=="closed" and restored.g.credits==before+20,"resident keeps property and one reward")
 var after=restored.g.duplicate(true);ck(not restored.alder_action("alder-resident","return",path).get("ok",false) and restored.g==after,"duplicate closure rejected")
 if not action(restored,"alder-theo","contact",path):quit(1);return
 ck(restored.g.alderBasin.contact,"optional Theo contact preserved")
 ck(door(restored,"operations"),"ordinary return to institution")
 ck(action(restored,"alder-assignment","depart",path) and restored.g.alderBasin.phase=="closed","revisit preserves completed disposition")
 var complete=State.new();ck(complete.load_case(path) and complete.g.alderBasin.contact and complete.g.alderBasin.disposition=="relocated","closed chapter survives reload")
 var combat=State.new();ck(combat.load_case("user://alder-guardian-ready.json"),"reload earned alternate resolution fixture")
 if not action(combat,"alder-guardian","battle",path):quit(1);return
 ck(combat.g.battle!=null and combat.g.battle.enemy.id==State.AlderBasin.GUARDIAN and combat.g.battle.alder_guardian,"battle native guardian and tagged case")
 var mid=State.new();ck(mid.load_case(path) and mid.g.battle.alder_guardian,"battle save restores case authority")
 ck(combat.action("retreat").ok and combat.g.alderBasin.rhea and combat.g.alderBasin.phase=="surveying","withdraw preserves earned evidence and allows retry")
 if not action(combat,"alder-guardian","battle",path):quit(1);return
 for i in range(65):
  if combat.g.battle==null:break
  var p=combat.g.party[int(combat.g.active)]
  var opts=combat.battle_techniques(p).filter(func(n):return combat.data.moves[n].get("power",0)>0 and combat.move_details(n).allowed)
  if opts.is_empty():break
  opts.sort_custom(func(x,y):return combat.move_details(x).damage>combat.move_details(y).damage)
  var r=combat.action("move",opts[0],0.0)
  if not r.get("ok",false):break
 ck(combat.g.battle==null and combat.g.alderBasin.phase=="resolved" and combat.g.alderBasin.disposition=="stabilized","actual legal turns resolve guardian")
 if combat.g.alderBasin.phase=="resolved":
  ck(door(combat,"alder_town"),"combat route returns to owner")
  action(combat,"alder-resident","return",path)
  ck(combat.g.alderBasin.phase=="closed","combat outcome resolved same local human problem")
 print("ALDER BASIN ",checks," checks / ",failures," failures");quit(1 if failures else 0)
