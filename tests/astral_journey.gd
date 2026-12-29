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
	var s=State.new();s.set_ecology_enabled(false);s.choose("AWE-004");s.g.flags.deployed=true;s.visit("archive");s.g.x=8;s.g.y=3
	check(not s.flag("astralAccess"),"expedition not yet begun")
	point(s,"astral-entry");check(not s.flag("astralAccess") and s.map_data().doors.all(func(d):return d.to!="astral"),"archive clue no longer grants a motel shortcut")
	s.visit("operations");s.g.x=12;s.g.y=5;route(s,Vector2i(16,2));check(s.g.map=="expedition","dedicated chamber reached")
	point(s,"realm-astral");check(s.enter_realm("astral").ok,"launch through intentional field array")
	check(not s.valid_cell(Vector2i(0,0),s.map_data()),"void cannot be traversed")
	point(s,"astral-approach-west");point(s,"astral-approach-east");point(s,"traversal-astral-approach")
	check(s.establish_traversal("astral-approach-span","partner",0),"bridge establishes actual path")
	route(s,Vector2i(16,3));check(s.g.map=="astral","second zone")
	point(s,"astral-arrival");check(s.g.observations.has("astral-arrival"),"actual displaced transcript recorded")
	point(s,"astral-terminus");check(not s.flag("astralFiled"),"premature final interaction cannot bypass plinths")
	point(s,"astral-west");check(s.flag("astralWest"),"west plinth commits")
	point(s,"astral-east");check(s.flag("astralEast"),"east plinth commits")
	point(s,"wild110");check(s.g.battle!=null and s.g.battle.enemy.id=="AWE-110" and s.g.battle.field=="Astral Plane","real native Astral encounter")
	if s.g.battle!=null:s.action("retreat")
	var credits=s.g.credits;var anchors=s.g.anchors.Dimensional
	route(s,Vector2i(16,2));check(s.g.map=="astral_vault","heart accessible")
	point(s,"astral-heart");check(s.complete_astral("listen").ok and s.flag("astralFiled") and s.g.credits==credits+40 and s.g.anchors.Dimensional==anchors+2,"complete expedition grants one real reward")
	check(not s.complete_astral("return").ok and s.g.credits==credits+40,"repeat cannot duplicate reward")
	var path="user://astral-expedition.json";check(s.save_case(path),"Astral state saved")
	var r=State.new();check(r.load_case(path) and r.g.map=="astral_vault" and r.flag("astralFiled"),"Astral restore persists exact progression")
	route(r,Vector2i(15,18));route(r,Vector2i(15,18));check(r.g.map=="expedition","actual return portal restores expedition chamber")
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
