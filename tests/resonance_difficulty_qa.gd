extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	if not s.has_method("set_difficulty"):
		check(false,"four recovered difficulty modes accessible in native state");quit(1);return
	check(not s.set_difficulty("undefined"),"invalid difficulty rejected")
	var standard=State.new();standard.choose("AWE-004");standard.begin_battle("AWE-010","wild","QA",false)
	var narrative=State.new();narrative.choose("AWE-004");check(narrative.set_difficulty("Narrative"),"Narrative is configurable before encounter");narrative.begin_battle("AWE-010","wild","QA",false)
	var odds=standard.bind_chance("Standard");check(narrative.bind_chance("Standard")==odds,"narrative does not change binding odds")
	var sh=int(standard.g.party[0].hp);var nh=int(narrative.g.party[0].hp)
	standard.action("move","Observe");narrative.action("move","Observe")
	check(nh-int(narrative.g.party[0].hp)<sh-int(standard.g.party[0].hp),"Narrative actually reduces incoming damage")
	check(not narrative.set_difficulty("Critical"),"cannot change difficulty during encounter")
	s.choose("AWE-004");s.set_difficulty("Operational");s.begin_battle("AWE-037","wild","QA",false)
	check(s.enemy_intent().kind=="charge","carrier affinity profile opens with announced charge")
	var hp=int(s.g.party[0].hp);var r=s.action("move","Strike");check(r.enemy_action=="charge" and s.g.party[0].hp==hp,"announced charge deals zero damage")
	s.g.battle.charging=false;s.g.battle.turn=3;s.g.battle.enemy.hp=s.g.battle.enemy.maxHp
	var plan=s.enemy_intent();check(plan.kind=="attack","full health carrier announces attack")
	r=s.action("move","Strike");check(r.enemy_action=="attack" and not r.has("recovery_attempt"),"player damage cannot rewrite an announced attack into recovery")
	var h=State.new();h.choose("AWE-004");h.set_difficulty("Critical");h.begin_battle("AWE-010","wild","QA",false)
	h.g.battle.turn=1;h.g.battle.last="Strike";h.g.battle.recent_repeat=false
	check(h.enemy_intent().kind=="test","counter cannot anticipate current selection")
	r=h.action("move","Strike");check(r.enemy_action=="attack" and h.g.battle.status.enemy_guard==0,"current repeated move does not rewrite announced test")
	h.g.battle.turn=1;check(h.enemy_intent().kind=="ward","prior committed repetition can prompt announced adaptive ward")
	r=h.action("move","Observe");check(r.enemy_action=="ward" and h.g.battle.status.enemy_guard==1,"actual adaptive ward established once")
	var path="user://difficulty-test.json";check(h.save_case(path),"active difficulty state saved")
	var restored=State.new();check(restored.load_case(path) and restored.g.difficulty=="Critical" and restored.g.battle.difficulty=="Critical","difficulty and active battle snapshot persist")
	quit(1 if fails else 0)
