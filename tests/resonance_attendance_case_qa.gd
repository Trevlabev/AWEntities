extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	s.g.flags.register=true
	s.visit("orientation");s.g.x=10;s.g.y=5
	var first=s.interact("briefing")
	check(not s.flag("orientation") and first.pages.size()==8,"expanded briefing begins physical response")
	s.g.x=14;s.g.y=5
	var call=s.interact("call")
	check(call.has("observation") and s.g.observations.has("call"),"telephone can be investigated as durable evidence")
	check(s.choose_orientation_response("ground").ok,"physical response selected")
	s.g.x=4;s.g.y=5;s.interact("story-notice");s.g.x=10;s.g.y=5;s.interact("briefing")
	s.visit("reception");s.g.x=13;s.g.y=7;s.interact("story-punchclock")
	s.g.x=2;s.g.y=5;s.interact("story-quality-misdirected-mail")
	s.visit("orientation");s.g.x=10;s.g.y=5
	check(s.interact("briefing").kind=="orientationDebrief","recovered records lead to Vale investigation")
	if not s.has_method("resolve_orientation_debrief"):
		check(false,"resolve orientation choice method exists");quit(1);return
	s.g.x=8
	check(not s.resolve_orientation_debrief("restricted").get("ok",false),"cannot make decision from arbitrary position")
	s.g.x=10
	var r=s.resolve_orientation_debrief("restricted")
	check(r.ok and not r.pages.is_empty(),"deliberate decision produces original character dialogue")
	check(not s.resolve_orientation_debrief("witness").get("ok",false),"decision cannot be replayed")
	check(s.save_case("user://attendance-test.json"),"case can be saved")
	var restored=State.new()
	check(restored.load_case("user://attendance-test.json") and restored.g.orientationDebrief=="restricted","decision persists on reopen")
	restored.visit("operations")
	var deploy=restored.data.maps.operations.points.filter(func(p):return p.id=="deploy")[0]
	restored.g.x=deploy.x;restored.g.y=deploy.y+1
	var dispatch=restored.interact("deploy")
	check(dispatch.pages.any(func(p):return "attendance" in p.text.to_lower()),"actual dispatch acknowledges the completed optional opening investigation")
	quit(1 if fails else 0)
