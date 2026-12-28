extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func setup()->RefCounted:
 var s=State.new();s.choose("AWE-004");s.g.flags.training=true;s.visit("lab");s.g.x=15;s.g.y=8
 return s
func run():
 var s=setup()
 ck(not s.resolve_rhea_motivation("help").get("ok",false),"cannot choose relationship before exercise")
 s.interact("rival");var credits=s.g.credits;var xp=s.g.party[0].xp
 # Real enemy response resolves a defeated supervised evaluation, without fake win reward.
 s.g.party[0].hp=1;s.g.battle.turn=0
 var r=s.enemy_turn("The recruit pauses")
 ck(r.get("lost",false) and s.flag("rival") and s.g.rheaEvaluation=="lost","defeat records evaluation and opens field assignment")
 ck(s.g.credits==credits and s.g.party[0].xp==xp,"no victory reward on loss")
 s.g.x=15;s.g.y=8;r=s.interact("rival")
 ck(r.kind=="rheaPersonal" and r.pages[0].text.contains("stopped"),"Rhea acknowledges the actual defeat without shame")
 var choices=["curiosity","help","experience","ambition","uncertain"]
 for choice in choices:
  var x=setup();x.interact("rival");x.g.battle.enemy.hp=1;var v=x.action("move","Strike")
  ck(v.get("won",false) and x.g.rheaEvaluation=="won","actual victory records distinct outcome "+choice)
  r=x.interact("rival");ck(r.kind=="rheaPersonal","optional personal scene follows exercise")
  var response=x.resolve_rhea_motivation(choice)
  ck(response.get("ok",false) and x.g.rheaMotivation==choice,"choice recorded "+choice)
  ck(not x.resolve_rhea_motivation("help").get("ok",false),"personal declaration cannot replay")
  var path="user://rhea-motivation-"+choice+".json";ck(x.save_case(path),"save personal choice")
  var y=State.new();ck(y.load_case(path) and y.g.rheaMotivation==choice,"reopen exact motivation")
  y.visit("hall");y.g.flags.deployed=true;y.evidence("clerk");y.evidence("register");y.evidence("broadcast");y.g.x=16;y.g.y=7
  r=y.interact("rhea-midpoint");ck(r.pages.any(func(p):return p.text.contains(y.rhea_personal_definition.choices[choice].midpoint)),"midpoint recalls what player said")
  y.visit("operations");y.g.flags.certification=true;y.g.x=12;y.g.y=6
  r=y.interact("rhea-closing");ck(r.pages.any(func(p):return p.text.contains(y.rhea_personal_definition.choices[choice].closing)),"closing recalls actual motivation")
 quit(1 if fails else 0)
