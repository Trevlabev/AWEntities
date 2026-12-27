extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg):
	if v:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("motel")
	ck(s.property_phase()==0,"ordinary initial property")
	s.evidence("clerk");ck(s.property_phase()==1,"first evidence changes investigation phase")
	s.evidence("register");s.evidence("broadcast");ck(s.property_phase()==2,"three traces establish escalating threshold")
	s.visit("thirteen");s.begin_battle("AWE-064","boss","Broadcast Interference",true);ck(s.property_phase()==3,"actual carrier confrontation")
	s.g.battle=null;s.g.flags.boss=true;ck(s.property_phase()==3,"interference until resolved")
	s.resolve("monitor");ck(s.property_phase()==4,"committed settlement")
	quit(1 if fails else 0)
