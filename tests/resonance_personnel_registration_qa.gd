extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.g.x=7;s.g.y=6
	var r=s.interact("register")
	if r.kind!="registration" or s.flag("register") or not s.has_method("register_recruit"):
		push_error("FAIL actual personnel enrollment must await player signature");quit(1);return
	if s.register_recruit("  ").get("ok",false) or s.flag("register"):push_error("FAIL empty identity must not grant registration");quit(1);return
	var result=s.register_recruit("  Agent Morgan  ")
	if not result.ok or s.g.name!="Agent Morgan" or not s.flag("register"):push_error("FAIL actual identity not committed");quit(1);return
	if s.register_recruit("Other name").get("ok",false):push_error("FAIL registered identity cannot silently be overwritten");quit(1);return
	var path="user://recruit-qa.json"
	var restored=State.new()
	if not s.save_case(path) or not restored.load_case(path) or restored.g.name!="Agent Morgan":push_error("FAIL identity persistence");quit(1);return
	print("PASS actual optional call sign, explicit personnel registration and restoration")
	quit(0)
