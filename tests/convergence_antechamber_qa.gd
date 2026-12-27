extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
	if ok: print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,p:Vector2i):
	var r=s.route(p);assert(not r.is_empty())
	for d in r.steps:assert(s.step(d.x,d.y))
func look(s,id):
	for p in s.map_data().points:
		if p.id==id:go(s,Vector2i(p.x,p.y));return s.interact(id)
	return {}
func run():
	for starter in ["AWE-001","AWE-004","AWE-007"]:
		var s=State.new();s.choose(starter);s.g.flags.deployed=true;s.visit("guest12");s.g.x=10;s.g.y=8
		ck(not s.valid_cell(Vector2i(14,3),s.map_data()),"hidden threshold solid before understanding")
		ck(not s.point_available("guest12-memory"),"no premature personal revelation")
		look(s,"story-guest-twelve-bird");ck(not s.open_antechamber("share"),"one source does not grant access")
		look(s,"story-guest-twelve-meal");var r=look(s,"story-guest-twelve-bird")
		ck(r.kind=="antechamberChoice","bird and breakfast establish choice")
		ck(not s.open_antechamber("announce"),"public calling fails respectful relationship")
		ck(s.open_antechamber("share"),"all three starters can open remembered alcove")
		ck(s.valid_cell(Vector2i(14,3),s.map_data()) and s.point_available("guest12-memory"),"canonical new cell accessible")
		go(s,Vector2i(14,3));ck(s.position()==Vector2i(14,3),"real traversal into previously blocked niche")
		var path="user://antechamber-"+starter+".json";ck(s.save_case(path),"checkpoint inside remembered geometry")
		var t=State.new();ck(t.load_case(path) and t.position()==Vector2i(14,3),"restore exact position")
		r=t.interact("guest12-memory");ck(t.g.antechamber=="filed" and r.pages.size()>=2,"quiet personal evidence earned only inside")
		ck(t.interact("guest12-memory").pages.is_empty(),"no duplicate cinematic")
		ck(t.step(0,1),"exit safe")
		ck(t.save_case(path) and State.new().load_case(path),"finding persists")
	quit(1 if fails else 0)
