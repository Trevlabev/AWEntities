extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	check(m.screen.size==Vector2(480,288) and m.screen.scale==Vector2(2,2) and m.camera.zoom==Vector2(2,2),"960x576 native canvas and logical coordinates")
	var begin=m.title_layer.get_children().filter(func(n):return n is Button and n.text=="NEW INVESTIGATION")[0]
	begin.pressed.emit();await process_frame
	if m.modal:
		var confirm=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="BEGIN NEW")
		check(confirm.size()==1,"saved-record replacement requires explicit confirmation")
		if confirm.size()==1:confirm[0].pressed.emit();await process_frame
	check(m.opening_index==0 and not m.running and m.opening_layer.name=="OpeningCinematic","actual title action begins cinematic")
	var art=m.opening_layer.get_children().filter(func(n):return n is TextureRect)[0]
	check(art.texture.get_width()>=1600 and art.texture.get_height()>=900,"original high-resolution Bureau cinema art")
	m.advance_opening();await process_frame
	art=m.opening_layer.get_children().filter(func(n):return n is TextureRect)[0]
	check(m.opening_index==1 and art.texture.resource_path.ends_with("street.webp") and m.opening_layer.get_node_or_null("StreetTraffic_0")!=null and m.opening_layer.get_node_or_null("CinematicRain")!=null,"layered ordinary world cinematic with actual traffic and rain")
	m.advance_opening();await process_frame
	check(m.opening_index==2 and m.opening_shots.size()==5,"expanded directed opening includes actual Twelve Pines prelude")
	m.advance_opening();await process_frame
	check(m.opening_layer.get_node_or_null("CounterKey")!=null and m.opening_layer.get_node_or_null("ReturnedKey")!=null,"Mara scene uses independent animated anomaly props")
	m.advance_opening();await process_frame
	check(m.opening_index==4,"cinematic returns to recruitment after the witness prelude")
	m.finish_opening();await process_frame
	check(m.running and m.opening_index==-1 and m.state.g.map=="reception","skip transfers to actual playable case")
	check(m.world.get_node("Ground").tile_set.tile_size==Vector2i(48,48) and m.world.get_node("Ground").scale==Vector2(.5,.5),"48px real terrain cells preserve 24-unit movement")
	check(m.player.texture.get_size()==Vector2(128,192),"high-res recruitment atlas")
	check(load("res://assets/sprites/AWE-001-front.png").get_size()==Vector2(256,256),"high-resolution battle asset")
	m.state.visit("orientation");m.load_map();m.show_pages([{"speaker":"INSTRUCTOR VALE","role":"vale","text":"Welcome to the Directorate."}],m.close_panel);await process_frame
	check(m.layer.get_children().filter(func(n):return n is TextureRect and n.texture.resource_path.contains("/actors/vale-")).size()==1 and m.layer.get_node_or_null("ConversationPortrait")!=null,"actual speaker sprite and high-detail conversation portrait presentation")
	m.queue_free();await process_frame;quit(1 if failures else 0)
