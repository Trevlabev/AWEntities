extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func check(ok:bool,name:String):
	if ok:print("PASS "+name)
	else:fails+=1;push_error("FAIL "+name)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.g.flags.register=true;s.visit("orientation");s.g.x=10;s.g.y=5
	var first=s.interact("briefing")
	check(not s.flag("orientation") and first.get("pages",[]).any(func(p):return p.has("sceneAction")),"first briefing starts authored incident instead of instantly granting clearance")
	if not s.has_method("choose_orientation_response"):
		check(false,"new physical prologue response is canonical");quit(1);return
	for choice in ["ground","trace"]:
		var x=State.new();x.g.flags.register=true;x.visit("orientation");x.g.x=10;x.g.y=5;x.interact("briefing")
		x.g.x=14;x.g.y=5
		check(x.interact("call").kind=="orientationResponse","actual telephone interaction demands response")
		check(x.choose_orientation_response(choice).ok,"explicit recruit response commits")
		check(not x.flag("orientation"),"lab remains locked before physical followup")
		x.g.x=10;x.g.y=5;check(not x.interact("briefing").is_empty() and not x.flag("orientation"),"return without actual investigation cannot grant clearance")
		var pt=Vector2i(4,6) if choice=="ground" else Vector2i(16,7)
		x.g.x=pt.x;x.g.y=pt.y-1
		var target="story-notice" if choice=="ground" else "story-quality-empty-queue"
		x.interact(target);check(x.g.orientationEvent.stage=="ready","physical investigation resolves chosen next action")
		x.g.x=10;x.g.y=5
		var done=x.interact("briefing");check(x.flag("orientation") and done.pages.size()>=2 and x.g.orientationEvent.choice==choice,"actual Vale scene unlocks compatibility and preserves choice")
		var path="user://prologue-choice-"+choice+".json";check(x.save_case(path),"save interactive prologue")
		var restored=State.new();check(restored.load_case(path) and restored.g.orientationEvent.stage=="resolved" and restored.g.orientationEvent.choice==choice,"persistent unique prologue branch")
	quit(1 if fails else 0)
