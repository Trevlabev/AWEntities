extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func route(s,target:Vector2i):
	var r=s.route(target)
	if r.is_empty():check(false,"route exists to "+str(target));return
	for v in r.steps:
		if not s.step(v.x,v.y):check(false,"committed movement "+str(v));return
func point(s,id:String):
	var p=s.map_data().points.filter(func(v):return v.id==id)[0]
	route(s,Vector2i(p.x,p.y));return s.interact(id)
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("archive");s.g.x=8;s.g.y=3
	check(not s.flag("astralAccess"),"threshold initially closed");s.save_case("user://astral-entry-fixture.json")
	point(s,"astral-entry");check(s.flag("astralAccess"),"actual adjacent object grants threshold")
	route(s,Vector2i(10,2));check(s.g.map=="astral" and s.position()==Vector2i(15,17),"actual portal enters white-void map")
	check(not s.valid_cell(Vector2i(0,0),s.map_data()),"void cannot be traversed")
	point(s,"astral-arrival");check(s.g.observations.has("astral-arrival"),"actual displaced transcript recorded")
	point(s,"astral-terminus");check(not s.flag("astralFiled"),"premature final interaction cannot bypass plinths")
	point(s,"astral-west");check(s.flag("astralWest"),"west plinth commits")
	point(s,"astral-east");check(s.flag("astralEast"),"east plinth commits")
	point(s,"wild110");check(s.g.battle!=null and s.g.battle.enemy.id=="AWE-110" and s.g.battle.field=="Astral Plane","real native Astral encounter")
	if s.g.battle!=null:s.action("retreat")
	var credits=s.g.credits;var anchors=s.g.anchors.Dimensional
	point(s,"astral-terminus");check(s.flag("astralFiled") and s.g.credits==credits+40 and s.g.anchors.Dimensional==anchors+2,"complete expedition grants one real reward")
	point(s,"astral-terminus");check(s.g.credits==credits+40,"repeat cannot duplicate reward")
	var path="user://astral-expedition.json";check(s.save_case(path),"Astral state saved")
	var r=State.new();check(r.load_case(path) and r.g.map=="astral" and r.flag("astralFiled"),"Astral restore persists exact progression")
	route(r,Vector2i(15,18));check(r.g.map=="archive","actual return portal restores archive")
	check(not r.flag("certification"),"optional expedition does not grant main certification")
	# A malformed pre-existing document must never prevent a new save.
	var bad_path="user://malformed-astral-"+str(Time.get_ticks_usec())+".json"
	var f=FileAccess.open(bad_path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":{"unrelated":true}}));f.close()
	check(not r.load_case(bad_path),"malformed prior native case rejected")
	check(r.save_case(bad_path),"new save safely replaces malformed prior document")
	var malformed=r.g.duplicate(true);malformed.erase("visited")
	f=FileAccess.open(bad_path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":malformed}));f.close()
	check(not r.load_case(bad_path),"malformed visited list rejected before Astral validation")
	print("ASTRAL JOURNEY FAILURES ",failures);quit(1 if failures else 0)
