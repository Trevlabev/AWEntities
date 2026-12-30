extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.certification=true;s.g.rivalPartner="AWE-007"
	s.visit("lab");s.g.x=15;s.g.y=8
	var offer=s.interact("rival")
	check(offer.kind=="rivalRematch" and s.g.battle==null,"optional rematch does not start without player decision")
	check(s.begin_rival_rematch() and s.g.battle.enemy.id=="AWE-008" and s.g.battle.enemy_queue[0].id=="AWE-037","rival fields a committed two-partner party from prior lineage")
	var b=s.g.battle;var c=s.g.credits;var xp=s.g.party[0].xp;b.enemy.hp=1
	var result=s.action("move","Strike")
	check(result.opponent_changed and b.opponent_index==1 and b.enemy.id=="AWE-037" and b.defeated==["AWE-008"] and b.enemy_queue.is_empty(),"first knockout advances exactly one opponent without ending encounter")
	check(s.g.credits==c and s.g.party[0].xp==xp and not s.flag("rivalRematch"),"no premature victory rewards")
	var path="user://encounter-party-"+str(Time.get_ticks_usec())+".json";check(s.save_case(path),"save second opponent")
	var restored=State.new();check(restored.load_case(path) and restored.g.battle.enemy.id=="AWE-037" and restored.g.battle.opponent_index==1 and restored.g.battle.defeated==["AWE-008"],"restoration keeps opposing party index")
	restored.g.battle.enemy.hp=1;result=restored.action("move","Strike")
	check(result.won and result.xp==12 and result.credits==15 and restored.flag("rivalRematch"),"full opposing party awards combined reward exactly once")
	check(not restored.begin_rival_rematch(),"completed rematch cannot be farmed")
	s.g.battle=null;s.begin_battle("AWE-064","boss","Broadcast Interference",true);b=s.g.battle
	b.enemy.hp=25
	result=s.action("move","Strike")
	check(result.ok and not result.get("phase_shift",false) and b.phase==1,"complete first form remains in combat at former half-health threshold")
	b.enemy.hp=1;var prior=int(s.g.party[0].hp)
	result=s.action("move","Strike")
	check(result.get("phase_shift",false) and b.phase==2 and b.charging and s.g.party[0].hp==prior,"first form depleted; announces second phase without automatic damage")
	check(s.enemy_intent().kind=="surge" and s.enemy_intent().move=="Dead Air","phase two forecast names true surge")
	result=s.action("move","Disrupt")
	check(result.enemy_action=="interrupted" and not b.charging and b.phase==2,"player can interrupt phase two attack")
	b.enemy.hp=1;result=s.action("move","Strike")
	check(result.won and s.flag("boss") and s.g.battle==null,"boss final defeat resolves once")
	print("ENCOUNTER QA FAILURES ",failures);quit(1 if failures else 0)
