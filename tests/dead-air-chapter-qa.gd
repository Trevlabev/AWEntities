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
 var r=s.chapter2_action(id,a,path);ck(r.get("ok",false),"native "+id+" / "+a+" "+str(r.get("message","")))
 return r.get("ok",false)
func alder_action(s,id:String,a:String,path:String)->bool:
 if not go(s,id):ck(false,"reach "+id);return false
 return s.alder_action(id,a,path).get("ok",false)
func run():
 var path="user://dead-air-chapter-qa.json"
 var s=State.new();ck(s.load_case("user://alder-guardian-ready.json"),"load genuine earned guardian decision")
 ck(s.g.deadAirChapter==State.DeadAirChapter.fresh(),"existing record migrates without fabricated chapter state")
 ck(alder_action(s,"alder-guardian","relocate",path),"finish prior chapter disposition")
 ck(door(s,"alder_town"),"return to resident")
 ck(alder_action(s,"alder-resident","return",path),"actual prior chapter closed")
 ck(door(s,"operations"),"return to field operations")
 if not action(s,"chapter2-assignment","accept",path):quit(1);return
 if not action(s,"chapter2-assignment","depart",path):quit(1);return
 ck(s.g.map=="broadcast_ridge","arrive in new field region")
 ck(s.save_case("user://chapter2-ridge-arrival.json"),"genuine ridge arrival fixture")
 if not action(s,"chapter2-lena","consent",path):quit(1);return
 for id in ["programme","maintenance","copy"]:
  if not action(s,"chapter2-"+id,"record",path):quit(1);return
 ck(go(s,"chapter2-compare"),"reach comparison")
 var snapshot=s.g.duplicate(true)
 ck(not s.chapter2_action("chapter2-compare","prediction",path).ok and s.g==snapshot,"wrong inference changes no state")
 ck(not s.chapter2_action("chapter2-compare","fault",path).ok and s.g==snapshot,"single source explanation correctly rejected")
 if not action(s,"chapter2-compare","conditional",path):quit(1);return
 ck(s.g.deadAirChapter.phase=="verified","evidence provably unlocks field work")
 if not action(s,"chapter2-marker","marker",path):quit(1);return
 ck(door(s,"broadcast_station"),"physical route to relay station")
 ck(s.save_case("user://chapter2-station-arrival.json"),"genuine station arrival fixture")
 if not action(s,"chapter2-isolate","isolate",path):quit(1);return
 ck(go(s,"chapter2-check") and s.save_case("user://chapter2-before-check.json"),"earned independent receiver witness fixture")
 if not action(s,"chapter2-check","check",path):quit(1);return
 ck(s.g.deadAirChapter.phase=="manifested","independent observation reveals Refrain")
 var resumed=State.new();ck(resumed.load_case(path) and resumed.g.deadAirChapter.independent,"manifestation and record save/reload")
 if not action(resumed,"chapter2-tone","tone",path):quit(1);return
 ck(resumed.save_case("user://chapter2-refrain-ready.json"),"genuine Refrain decision fixture")
 if not action(resumed,"chapter2-refrain","reconcile",path):quit(1);return
 ck(resumed.g.deadAirChapter.disposition=="reconciled","peaceful result")
 var credits=resumed.g.credits
 if not action(resumed,"chapter2-custody","anonymized",path):quit(1);return
 ck(resumed.g.deadAirChapter.phase=="closed" and resumed.g.credits==credits+25,"custody decision and reward")
 ck(not resumed.chapter2_action("chapter2-custody","sealed",path).ok,"duplicate custody rejected")
 var saved=State.new();ck(saved.load_case(path) and saved.g.deadAirChapter.custody=="anonymized","persistent protected custody")
 ck(saved.save_case("user://chapter2-closed.json"),"earned resolution fixture")
 ck(door(saved,"broadcast_ridge"),"native return via ridge")
 if not action(saved,"chapter2-return","return",path):quit(1);return
 ck(saved.g.map=="operations" and saved.g.deadAirChapter.phase=="closed","return preserves evidence")
 var combat=State.new();ck(combat.load_case("user://chapter2-refrain-ready.json"),"earned alternate branch")
 if not action(combat,"chapter2-refrain","battle",path):quit(1);return
 ck(combat.g.battle.enemy.id=="AWE-082" and combat.g.battle.dead_air_chapter,"real Refrain battle")
 ck(combat.save_case("user://chapter2-battle-active.json"),"earned live battle fixture")
 ck(combat.action("retreat").ok and combat.g.deadAirChapter.phase=="manifested","retreat preserves decision")
 if not action(combat,"chapter2-refrain","battle",path):quit(1);return
 for i in range(65):
  if combat.g.battle==null:break
  var p=combat.g.party[int(combat.g.active)]
  var opts=combat.battle_techniques(p).filter(func(n):return combat.data.moves[n].get("power",0)>0 and combat.move_details(n).allowed)
  if opts.is_empty():break
  opts.sort_custom(func(x,y):return combat.move_details(x).damage>combat.move_details(y).damage)
  if not combat.action("move",opts[0],0.0).get("ok",false):break
 ck(combat.g.battle==null and combat.g.deadAirChapter.phase=="resolved" and combat.g.deadAirChapter.disposition=="stabilized","combat achieves legitimate resolution")
 if combat.g.deadAirChapter.phase=="resolved":
  action(combat,"chapter2-custody","sealed",path)
  ck(combat.g.deadAirChapter.phase=="closed" and combat.g.deadAirChapter.custody=="sealed","alternate custody choice")
 print("DEAD AIR CHAPTER ",checks," checks / ",failures," failures");quit(1 if failures else 0)
