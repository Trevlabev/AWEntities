extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(v:bool,msg:String):
	if v:print("PASS "+msg)
	else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.visit("thirteen")
	s.g.flags.spoke=true
	s.begin_battle("AWE-064","boss","Broadcast Interference",true)
	var b=s.g.battle
	ck(not s.carrier_protocol().get("isolate_ready",false),"cannot isolate without evidence")
	ck(not s.action("carrier","isolate").ok,"unqualified isolation changes no turn")
	s.g.attachmentTrial="filed";s.g.recordingTrial={"stage":"filed","stimulus":"silence"};s.g.antechamber="filed"
	b.observed=true;b.scanned=true;b.synced=false
	ck(not s.carrier_protocol().get("isolate_ready",false),"alignment needed")
	b.synced=true
	ck(s.carrier_protocol().get("isolate_ready",false),"three real case findings plus tools allow isolation")
	var hp=b.enemy.hp;var turn=b.turn
	var r=s.action("carrier","isolate")
	ck(r.get("phase_shift",false) and b.phase==2 and b.enemy.hp==hp and b.turn==turn+1,"isolate enters escalation without striking")
	ck(not b.observed and not b.synced and not s.carrier_protocol().ready,"new signal must be independently read")
	ck(not s.action("carrier","isolate").ok,"cannot repeat isolation")
	b.observed=true;b.synced=true
	ck(s.action("carrier","separate").get("evidence_resolution",false) and s.flag("carrierSeparated"),"complete full HP carrier resolution")
	ck(not s.action("carrier","separate").ok,"no double resolution")
	quit(1 if failures else 0)
