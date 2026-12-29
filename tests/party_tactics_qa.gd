extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.reserve.append(s.owned_unit("AWE-007"))
	check(s.exchange_partner(0,1) and s.g.party.size()==2 and s.g.reserve.is_empty(),"empty slot admits reserve without duplication")
	s.g.reserve.append(s.owned_unit("AWE-001"))
	check(s.exchange_partner(0,0) and s.g.party[0].id=="AWE-001" and s.g.reserve[0].id=="AWE-004","exchange moves unique partner between rosters")
	s.g.reserve[0].hp=0
	check(not s.exchange_partner(0,0),"cannot strand field lead")
	s.begin_battle("AWE-037","wild","Broadcast Interference",false)
	check(s.enemy_intent().kind=="charge" and s.forecast().contains("GATHER"),"suppression entity opens with telegraphed surge")
	check(not s.exchange_partner(0,1),"battle does not permit reserve exchange")
	var result=s.action("move","Observe")
	check(result.enemy_action=="charge" and s.g.battle.charging and s.enemy_intent().kind=="surge","telegraph corresponds to actual enemy charge")
	result=s.action("move","Disrupt")
	check(result.enemy_action=="interrupted" and not s.g.battle.charging,"player can interrupt actual charged response")
	s.g.battle=null
	var path="user://roster-qa.json";check(s.save_case(path),"roster saved")
	var r=State.new();check(r.load_case(path) and r.g.party[0].id=="AWE-001" and r.g.reserve[0].id=="AWE-004","exchange persists")
	print("PARTY TACTICS FAILURES ",failures);quit(1 if failures else 0)
