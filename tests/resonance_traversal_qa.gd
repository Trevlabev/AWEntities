extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=25;s.g.y=12
	var north=Vector2i(25,12);var south=Vector2i(25,16)
	check(not s.valid_cell(Vector2i(25,13),s.map_data()) and s.route(south).steps.size()>4,"unresolved span blocks direct crossing, original bridge remains usable")
	var r=s.interact("traversal-eastern-span")
	check(r.kind=="traversal" and not s.g.traversal.has("eastern-span"),"actual environmental point offers traversal investigation")
	check(not s.establish_traversal("eastern-span","artifact") and not s.establish_traversal("eastern-span","partner",1),"missing artifact and unrelated partner cannot open route")
	check(s.establish_traversal("eastern-span","partner",0),"conscious compatible partner establishes relation")
	check(s.valid_cell(Vector2i(25,13),s.map_data()) and s.route(south).steps.size()==4,"canonical route uses materialized crossing")
	check(s.step(0,1) and s.step(0,1) and s.position()==Vector2i(25,14),"actual movement crosses previous water cells")
	var path="user://resonance-traversal-"+str(Time.get_ticks_usec())+".json"
	check(s.save_case(path),"save on materialized crossing")
	var restored=State.new();check(restored.load_case(path) and restored.position()==Vector2i(25,14) and restored.g.traversal.has("eastern-span"),"restore valid position on opened route")
	check(restored.step(0,1) and restored.step(0,1) and restored.position()==south,"crossing remains usable after loading")
	# Incompatible lead can use another conscious party partner, or an independently earned artifact relation.
	var m=State.new();m.choose("AWE-001");m.g.flags.deployed=true;m.visit("road");m.g.x=25;m.g.y=12
	check(not m.establish_traversal("eastern-span","partner",0),"incompatible lead cannot invent traversal power")
	m.g.party.append(m.owned_unit("AWE-007"));check(m.establish_traversal("eastern-span","partner",1),"nonlead compatible partner offers traversal equally")
	print("TRAVERSAL QA FAILURES ",failures);quit(1 if failures else 0)
