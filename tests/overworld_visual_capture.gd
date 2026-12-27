extends SceneTree
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame
	game.start_case();game.state.choose("AWE-004");game.state.g.flags.deployed=true
	var output=OS.get_environment("OVERWORLD_CAPTURE");DirAccess.make_dir_recursive_absolute(output)
	for row in [["reception",5,8],["orientation",3,6],["lab",10,6],["operations",2,6],["road",9,4],["road",18,5],["road",25,8],["clearing",18,7],["motel",5,6],["hall",10,6],["guest04",10,8],["guest08",10,8],["guest12",10,8],["thirteen",10,7]]:
		game.state.visit(row[0]);game.state.g.x=row[1];game.state.g.y=row[2];game.load_map();await process_frame;await create_timer(.22).timeout;await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image();var file=output+"/"+row[0]+"-"+str(row[1])+"-"+str(row[2])+".png";image.save_png(file);print(file)
	game.queue_free();await process_frame;quit()
