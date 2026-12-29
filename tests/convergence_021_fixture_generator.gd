extends SceneTree
const State=preload("res://scripts/State.gd")
var directory=""
func stash(s,path:String):
	var f=directory+"/"+path+".json";assert(s.save_case(f));var checked=State.new();assert(checked.load_case(f),str(f));print(f)
func _initialize():
	directory=OS.get_environment("OVERWORLD_FIXTURES");DirAccess.make_dir_recursive_absolute(directory)
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=15;s.g.y=9;stash(s,"service-cut")
	s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.evidence("clerk");s.evidence("register");s.evidence("broadcast");s.visit("thirteen");s.g.x=5;s.g.y=5;s.interact("occupant");s.g.x=7;s.g.y=6;stash(s,"inez-interview")
	s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.g.flags.astralAccess=true;s.visit("astral");s.g.x=15;s.g.y=17;stash(s,"astral-architecture")
	s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=9;s.g.y=4;s.begin_battle("AWE-013","wild","Mycelial Network",false);stash(s,"battle-direct")
	for id in ["AWE-001","AWE-002","AWE-004","AWE-005","AWE-007","AWE-008"]:
		s=State.new();s.g.party=[s.owned_unit(id,14)];s.learn(id,1,true);s.g.flags.deployed=true;s.visit("road");s.g.x=9;s.g.y=4;stash(s,"morph-"+id)
	quit()
