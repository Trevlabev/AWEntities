extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
 var s=State.new();s.choose("AWE-004");s.g.flags.register=true;s.g.flags.orientation=true;s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.visit("expedition");s.g.x=6;s.g.y=6;s.g.name="Recruit"
 assert(s.save_case(OS.get_environment("REALM_BROWSER_FIXTURE")))
 quit()
