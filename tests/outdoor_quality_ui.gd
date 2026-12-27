extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame
	game.start_case();game.state.choose("AWE-004")
	var paths={}
	for id in ["road","clearing"]:
		game.state.visit(id);game.load_map();await process_frame
		var data=game.state.map_data()
		var ground=game.world.get_node_or_null("OutdoorTerrain")
		check(ground is Sprite2D,id+" has continuous authored terrain")
		if ground is Sprite2D:
			check(ground.texture.get_size()==Vector2(data.width*48,data.height*48),id+" exact native world extent")
			paths[ground.texture.resource_path]=true
		var decor=game.world.get_node_or_null("Objects/ForestUnderstory")
		check(decor!=null and decor.get_child_count()>=12,id+" dense natural understory")
		if decor:
			for item in decor.get_children():
				var cell:Vector2i=item.get_meta("decorative_cell",Vector2i(-1,-1))
				var bounded=cell.x>=0 and cell.y>=0 and cell.x<int(data.width) and cell.y<int(data.height)
				check(bounded and not data.walk[cell.y*int(data.width)+cell.x],id+" prop does not occupy traversable cell")
		var before=game.state.g.duplicate(true)
		await create_timer(.25).timeout
		check(game.state.g==before,id+" environmental presentation does not modify state")
	check(paths.size()==2,"two terrain compositions are location-specific")
	game.queue_free();await process_frame;quit(1 if failures else 0)
