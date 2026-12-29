extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-001")
	for id in ["AWE-004","AWE-007","AWE-010","AWE-013","AWE-022"]:s.g.party.append(s.owned_unit(id))
	s.begin_battle("AWE-001","wild","QA",false)
	var before=int(s.g.anchors.Standard);var result=s.action("bind","Standard",0.0)
	if not result.get("bound",false) or result.get("bound_destination")!="reserve" or s.g.party.size()!=6 or s.g.reserve.size()!=1 or s.g.reserve[0].id!="AWE-001" or int(s.g.anchors.Standard)!=before-1:
		push_error("FAIL duplicate identity acquisition destination mismatch");quit(1);return
	print("PASS already-present species captured into reserve is reported from actual destination")
	quit(0)
