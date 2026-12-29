extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 assert(s.load_case(OS.get_environment("CHAPTER_FIXTURES")+"/chapter-before-dark.json"))
 assert(s.return_switch_action("prepare").ok)
 assert(s.save_case("user://chapter-ready-dark.json"))
 print("ACTUAL CONNECTED READY DARK FIXTURE")
 quit()
