extends SceneTree
var checks=0
var fails=0
func _initialize():call_deferred("run")
func ck(ok:bool,why:String):
	checks+=1
	if ok:print("PASS ",why)
	else:fails+=1;printerr("FAIL ",why)
func expected(s)->Vector2i:
	var p=s.adjacent_point()
	return Vector2i(p.x,p.y) if not p.is_empty() else Vector2i(-1,-1)
func run():
	var app=load("res://scenes/Main.tscn").instantiate()
	root.add_child(app);await process_frame
	for n in ["fabula-optional-lab","return-after-fold","100-debrief-before"]:
		ck(app.state.load_case("user://"+n+".json"),"earned case restored "+n)
		app.start_case();await process_frame;await process_frame
		ck(app.wayfinding.has_method("preview_adjacent"),"actual optimized marker "+str(app.state.g.map))
		ck(app.wayfinding.adjacent==expected(app.state),"restored location marker exact "+str(app.state.g.map))
		var prior=app.state.g.duplicate(true)
		for i in 15:
			await process_frame
			ck(app.wayfinding.adjacent==expected(app.state),"idle marker read at earned checkpoint "+n)
		ck(app.state.g==prior,"visual idle keeps record unchanged "+n)
		app.refresh_hud()
		ck(app.wayfinding.adjacent==expected(app.state),"no one-frame marker blackout after actual HUD refresh "+n)
		await process_frame;await process_frame
		ck(app.wayfinding.adjacent==expected(app.state),"actual HUD projection after restoring "+n)
	app.queue_free();await process_frame
	print("EARNED MARKER ",checks," checks / ",fails," failures")
	quit(1 if fails else 0)
