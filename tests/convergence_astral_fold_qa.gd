extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg):
	if v:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func look(s,id):
	for p in s.map_data().points:
		if p.id==id:
			var r=s.route(Vector2i(p.x,p.y));assert(not r.is_empty())
			for v in r.steps:assert(s.step(v.x,v.y))
			return s.interact(id)
	return {}
func run():
	for starter in ["AWE-001","AWE-004","AWE-007"]:
		var s=State.new();s.set_ecology_enabled(false);s.choose(starter);s.g.flags.deployed=true;s.g.flags.astralAccess=true;s.visit("astral");s.g.x=15;s.g.y=17
		ck(not s.point_available("traversal-astral-fold") and not s.valid_cell(Vector2i(8,5),s.map_data()),"unobserved dimension is not walkable")
		look(s,"astral-west");ck(s.flag("astralWest") and s.point_available("traversal-astral-fold"),"actual observation reveals discontinuity")
		var r=look(s,"traversal-astral-fold");ck(r.kind=="traversal","real partner alignment")
		ck(s.establish_traversal("astral-fold","partner",0),"each starter can align the structure")
		var route=s.route(Vector2i(9,5))
		ck(not route.is_empty(),"actual route through the newly solid bridge")
		for v in route.steps:assert(s.step(v.x,v.y))
		ck(s.position()==Vector2i(9,5),"new bridge position committed")
		var path="user://fold-"+starter+".json";ck(s.save_case(path),"save folded realm")
		var other=State.new();ck(other.load_case(path) and other.position()==Vector2i(9,5),"restore valid position across void")
		ck(other.step(1,0) and other.step(1,0),"traverse into northern platform")
	quit(1 if fails else 0)
