extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.party[0].hp=200;s.g.party[0].maxHp=200
	s.begin_battle("AWE-013","wild","Mycelial Network",false);var b=s.g.battle;b.turn=3;b.charging=false
	var announced=s.enemy_intent();ck(announced.kind!="settle","unprepared encounter does not grant a free opening")
	var r=s.action("move","Scan Field");ck(r.get("enemy_action")!="settle","same-turn new scan cannot alter announced response")
	b.turn=3;b.charging=false;var prior=b.duplicate(true);var intent=s.enemy_intent();ck(intent.kind=="settle" and intent.caption.contains("COLONY"),"actual scanned environmental entity telegraphs behavior-specific alignment opening")
	ck(b==prior,"read-only behavior forecast")
	var hp=s.g.party[0].hp;var turn=b.turn;r=s.action("move","Guard");ck(r.enemy_action=="settle" and s.g.party[0].hp==hp and b.turn==turn+1,"preparation creates real non-damaging committed turn")
	b.charging=true;ck(s.enemy_intent().kind=="surge","prepared signal never erases an already committed surge")
	s.g.battle=null;s.begin_battle("AWE-061","wild","Standard Environment",false);b=s.g.battle;b.turn=3;b.repeat=true;ck(s.enemy_intent().kind=="settle" and s.enemy_intent().caption.contains("RECURSIVE"),"recursion has its own behavior and actual preparation")
	s.g.battle=null;s.set_difficulty("Operational");s.begin_battle("AWE-037","wild","Broadcast Interference",false);ck(s.forecast().contains("GATHER RESONANCE"),"advanced intent retains meaningful charge instruction")
	quit(1 if failures else 0)
