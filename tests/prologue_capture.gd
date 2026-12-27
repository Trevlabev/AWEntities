extends SceneTree
func _initialize():call_deferred("run")
func capture(file:String):
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	assert(image.get_width()>0 and image.get_height()>0)
	var dir=OS.get_environment("AWE_CAPTURE_DIR")
	assert(not dir.is_empty())
	assert(image.save_png(dir.path_join(file))==OK)
	print("Captured real viewport: "+file+" "+str(image.get_size()))
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.begin_opening()
	for i in range(m.opening_shots.size()):m.advance_opening()
	await create_timer(.3).timeout;await capture("01-arrival-walking.png")
	await create_timer(1.3).timeout;await capture("02-personnel.png")
	m.advance_opening();await create_timer(.8).timeout;await capture("03-rhea-walking.png")
	await create_timer(1).timeout;await capture("04-rhea-dialogue.png")
	m.advance_opening();await create_timer(.4).timeout;await capture("05-clock.png")
	m.advance_opening();await create_timer(1.7).timeout;await capture("06-orientation.png")
	while m.field_stage>=0:m.advance_opening()
	await process_frame;await capture("07-gameplay-handoff.png")
	m.queue_free();await process_frame;quit(0)
