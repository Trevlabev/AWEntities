extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func go(s,target):
	var route=s.route(target)
	assert(not route.is_empty())
	for d in route.steps:assert(s.step(d.x,d.y))
func look(s,id):
	for p in s.map_data().points:
		if p.id==id:go(s,Vector2i(p.x,p.y));return s.interact(id)
	return {}
func door(s,id):
	for d in s.map_data().doors:
		if d.to==id:go(s,Vector2i(d.x,d.y));return
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("motel");s.g.x=2;s.g.y=6
	look(s,"clerk");look(s,"registerClue");door(s,"hall");look(s,"broadcastClue");door(s,"guest04")
	assert(s.g.map=="guest04" and s.flag("roomAccess"))
	assert(s.save_case("user://convergence-fixture.json"));assert(State.new().load_case("user://convergence-fixture.json"))
	print(ProjectSettings.globalize_path("user://convergence-fixture.json"));quit(0)
