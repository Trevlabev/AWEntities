extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,why:String):
	checks+=1
	if ok:print("PASS ",why)
	else:failures+=1;printerr("FAIL ",why)
func oracle(s)->Vector2i:
	var p=s.adjacent_point()
	return Vector2i(p.x,p.y) if not p.is_empty() else Vector2i(-1,-1)
func run():
	var app=load("res://scenes/Main.tscn").instantiate()
	root.add_child(app);await process_frame
	app.start_case();await process_frame;await process_frame
	ck(is_instance_valid(app.wayfinding) and app.wayfinding.has_method("preview_adjacent"),"loaded actual Main scene with candidate field wayfinding")
	ck(app.running and app.state.g.map=="reception","fresh native reception")
	ck(app.wayfinding.adjacent==oracle(app.state),"initial marker matches live native adjacency")
	var from=app.state.position()
	app.busy=true
	var ev=InputEventKey.new();ev.physical_keycode=KEY_D;ev.pressed=true;app._input(ev)
	ck(app.buffered_step==Vector2i.RIGHT,"input buffered during actual movement")
	app.busy=false;await create_timer(.35).timeout
	ck(app.state.position()==from+Vector2i.RIGHT,"one real committed field step")
	ck(app.wayfinding.adjacent==oracle(app.state),"marker follows real committed movement")
	app.state.g.dir="up";await process_frame;await process_frame
	ck(app.wayfinding.adjacent==oracle(app.state),"instant facing refresh")
	app.modal=true;await process_frame;await process_frame
	ck(not app.wayfinding.visible,"marker hidden during actual modal state")
	app.modal=false;await process_frame;await process_frame
	ck(app.wayfinding.visible and app.wayfinding.adjacent==oracle(app.state),"marker exact again after modal")
	app.refresh_hud();await process_frame;await process_frame
	ck(app.wayfinding.adjacent==oracle(app.state),"HUD refresh does not leave a stale marker")
	app.queue_free();await process_frame
	print("INTEGRATED MARKER ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)
