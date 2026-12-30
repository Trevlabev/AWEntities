extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:failures+=1;push_error(what)
func _initialize():call_deferred("run")
func run():
 var folder=OS.get_environment("AWE_106_FIXTURES")
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var s=S.new();ck(s.load_case(folder+"/return-carrier-field-"+starter+".json"),"earned carrier record "+starter)
  ck(s.start_carrier_combat().kind=="battle","actual authorized carrier encounter")
  var hp=int(s.g.battle.enemy.hp)
  for move in ["Scan Field","Observe","Reconcile"]:
   ck(s.action("move",move).ok,"actual non-damaging procedure "+move)
  ck(s.carrier_protocol().isolate_ready and s.g.battle.enemy.hp==hp,"all evidence and full opposing HP")
  var r=s.action("carrier","isolate");ck(r.get("isolated",false) and s.g.battle.phase==2 and s.g.battle.enemy.hp==hp,"evidence-led inversion does not force damage reconstitution")
  for move in ["Observe","Reconcile"]:ck(s.action("move",move).ok,"actual phase-two non-damaging "+move)
  ck(s.carrier_protocol().ready,"separation available")
  r=s.action("carrier","separate")
  ck(r.get("evidence_resolution",false) and s.flag("carrierSeparated") and s.flag("boss") and s.g.battle==null,"carrier not destroyed; canon preserved")
  s=S.new();ck(s.load_case(folder+"/return-tribunal-guardian-"+starter+".json"),"earned guardian record "+starter)
  ck(s.start_tribunal_battle().kind=="battle","actual authorized guardian encounter")
  hp=int(s.g.battle.enemy.hp)
  for move in ["Observe","Scan Field","Reconcile"]:ck(s.action("move",move).ok,"actual guardian procedure "+move)
  ck(s.guardian_ready() and s.g.battle.enemy.hp==hp,"guardian can be understood without damage")
  r=s.action("guardian","stabilize");ck(r.get("guardian_stabilized",false) and s.g.liminalChapter.guardian=="stabilize" and s.g.battle==null,"peaceful guardian route intact")
 print("PEACEFUL COMPATIBILITY ",checks," checks ",failures," failures");quit(1 if failures else 0)
