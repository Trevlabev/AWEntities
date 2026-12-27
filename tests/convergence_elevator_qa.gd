extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.g.x=7;s.g.y=6;s.register_recruit("Marlow")
	check(not s.inspect_elevator("badge").get("ok",false),"no elevator inspection before boarding")
	s.g.x=17;s.g.y=6
	check(s.step(1,0) and s.g.map=="orientation" and s.elevator_in_transit(),"real reception threshold starts persistent transit")
	check(not s.step(1,0) and s.interact("briefing").is_empty(),"no field action during transit")
	check(s.inspect_elevator("reflection").get("ok",false),"inspect reflection")
	check(s.inspect_elevator("badge").get("ok",false) and not s.inspect_elevator("unknown").get("ok",false),"badge and validation")
	s.inspect_elevator("reflection");check(s.g.elevatorEvent.observations.size()==2,"duplicate inspection not recorded")
	var path="user://elevator.json";check(s.save_case(path),"save in transit")
	var o=State.new();check(o.load_case(path) and o.elevator_in_transit() and o.g.elevatorEvent.observations.size()==2,"resume exact transit")
	check(o.complete_elevator() and not o.elevator_in_transit() and not o.complete_elevator(),"arrive exactly once")
	check(not o.inspect_elevator("phone").get("ok",false),"cannot edit transit from outside")
	o.save_case(path);var x=State.new();check(x.load_case(path) and x.g.elevatorEvent.stage=="arrived","arrival persists")
	quit(1 if fails else 0)
