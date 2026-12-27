extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	for choice in ["private","sealed"]:
		var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=3;s.g.y=7
		var r=s.interact("rhea-field");check(r.pages.size()==3 and s.g.rheaCase.offered,"actual field conversation opens personal investigation")
		check(s.rhea_case_details().status=="search" and s.resolve_rhea_case(choice).is_empty(),"unfound form prevents resolution")
		s.g.x=29;s.g.y=8;r=s.interact("rhea-form")
		check(s.g.rheaCase.found and r.message.contains("E. Ward") and s.rhea_case_details().status=="return","real environment point recovers named record")
		check(s.resolve_rhea_case(choice).is_empty(),"cannot decide on another person's record remotely")
		s.g.x=3;s.g.y=7;r=s.interact("rhea-field")
		check(r.kind=="rheaCaseChoice","return triggers distinct narrative decision")
		var before=s.g.evidence.duplicate();r=s.resolve_rhea_case(choice)
		check(r.pages.size()==2 and s.g.rheaCase.choice==choice and s.rhea_case_details().status=="resolved","actual authored "+choice+" outcome and followup")
		check(s.resolve_rhea_case(choice).is_empty() and s.g.evidence==before and not s.flag("roomAccess"),"personal story neither duplicates nor fabricates main case progress")
		var path="user://rhea-case-"+choice+"-"+str(Time.get_ticks_usec())+".json"
		check(s.save_case(path),"save personal case")
		var loaded=State.new();check(loaded.load_case(path) and loaded.g.rheaCase.choice==choice,"recover chosen personal consequence")
		loaded.g.flags.certification=true;loaded.g.flags.training=true;loaded.g.flags.rival=true;loaded.visit("lab");loaded.g.x=15;loaded.g.y=8
		r=loaded.interact("rival");check(r.message.contains("gave me back a name"),"later rival meeting acknowledges actual relationship")
	print("RHEA CASE FAILURES ",failures);quit(1 if failures else 0)
