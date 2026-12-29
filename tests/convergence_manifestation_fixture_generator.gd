extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():
	for id in ["AWE-001","AWE-004","AWE-007"]:
		var s=State.new();assert(s.load_case("user://definitive-"+id+".json"))
		# Explicit art timing fixture, not a claim the episode ordinarily grants level 8/14.
		s.g.party[0].merge(s.unit(id,8),true);assert(s.save_case("user://visual-"+id+".json"))
		var family=State.Progression.family(s.data,id)
		s.g.party[0].merge(s.unit(family.forms[1],14),true);assert(s.save_case("user://visual-"+family.forms[1]+".json"))
	quit()
