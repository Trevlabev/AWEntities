extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;push_error(m)
func run():
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  for difficulty in ["Narrative","Standard","Operational","Critical"]:
   var s=State.new();s.choose(starter);s.set_difficulty(difficulty);s.visit("lab")
   var lesson=s.map_data().points.filter(func(p):return p.id=="training")[0];s.g.x=lesson.x;s.g.y=lesson.y+1
   var r=s.interact("training")
   ck(r.kind=="battle" and s.g.battle.enemy.id==s.g.valePartner,"actual chosen Vale partner / "+starter+" "+difficulty)
   var name=str(s.data.entities[s.g.battle.enemy.id].name);var hp=s.g.battle.enemy.hp;var credit=s.g.credits
   for move in ["Observe","Reconcile","Guard"]:s.action("move",move)
   ck(s.training_details().ready and s.g.battle.enemy.hp==hp,"actual calibration without damage")
   ck(s.action("calibrate","complete").ok and s.flag("trainingCalibrated") and s.g.battle==null,"native lesson completion")
   ck(name in s.last_message and "Scribbit" not in s.last_message and "unharmed" in s.last_message,"completion names actual "+name)
   ck(s.g.credits==credit+10 and s.g.party.size()==1 and not s.g.research[s.g.valePartner].bound,"unchanged award and register identities")
   var rival=s.map_data().points.filter(func(p):return p.id=="rival")[0];s.g.x=rival.x;s.g.y=rival.y+1
   r=s.interact("rival")
   ck(r.kind=="battle" and r.pages.any(func(p):return "without forcing a knockout" in p.text) and r.pages.all(func(p):return "read the drawing" not in p.text),"Rhea acknowledges actual nonviolent practice")
 print("VALE CALIBRATION CONTINUITY ",checks," checks / ",failures," failures");quit(int(failures>0))
