extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.merge({"register":true,"orientation":true,"training":true,"rival":true,"deployed":true},true)
	s.visit("road");s.g.x=7;s.g.y=8;s.g.dir="right";s.begin_battle("AWE-001","wild","Broadcast Interference",false)
	# Valid isolated visual qualification fixture, deliberately low enemy HP.
	s.g.battle.enemy.hp=2;s.g.battle.synced=true;s.g.research["AWE-001"].level=5
	s.save_case("user://capture-fixture.json")
	var p=State.new();p.choose("AWE-004");p.g.flags.merge({"register":true,"orientation":true,"training":true,"rival":true,"deployed":true},true);p.g.observations=["story-punchclock","story-quality-misdirected-mail","call"];p.g.orientationDebrief="witness";p.visit("orientation");p.g.x=14;p.g.y=5;p.g.dir="up";p.save_case("user://phone-fixture.json")
	for id in ["AWE-001","AWE-004","AWE-007"]:
		var t=State.new();t.choose(id);t.visit("road");t.g.flags.deployed=true;t.g.x=7;t.g.y=8;t.begin_battle("AWE-037","wild","Broadcast Interference",false)
		t.save_case("user://signature-"+id+".json")
	quit()
