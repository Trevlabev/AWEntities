extends SceneTree
var fails=0
func ck(v:bool,m:String):
	if v:print("PASS "+m)
	else:fails+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame
	game.start_case();game.state.choose("AWE-004");game.state.g.flags.deployed=true;game.state.evidence("clerk");game.state.evidence("register");game.state.evidence("broadcast")
	game.state.visit("thirteen");game.state.g.x=2;game.state.g.y=6;game.load_map()
	var floor=game.world.get_node("ContinuousFloor")
	ck(floor.texture.resource_path.ends_with("chapter-thirteen-tension.webp"),"Room XIII has bespoke fused wood/cloth floor before resolution")
	var objects=game.world.get_node("Objects")
	for node in ["Obstacle_2","Point_story-coats","Point_story-mugs","Point_resolve"]:
		ck(objects.get_node(node).has_meta("chapter_art"),"original XIII integrated prop "+node)
	for n in game.world.get_node("FloorDetails").get_children():
		if n is Sprite2D and n.texture and n.texture.resource_path.ends_with("material-ornamental-rug.png"):ck(not n.visible,"no redundant carpet overlay")
	var before=game.state.local_map_details().cells.duplicate()
	game.state.g.flags.boss=true;game.state.g.flags.spoke=true;game.state.resolve("monitor");game.refresh_hud()
	ck(floor.texture.resource_path.ends_with("chapter-thirteen-settled.webp"),"committed settlement changes the actual physical floor")
	ck(objects.has_node("Point_rhea-thirteen") and objects.get_node("Obstacle_2/RadioInterference").quiet,"Rhea remains and signal falls quiet")
	ck(before==game.state.local_map_details().cells,"visual material changes cannot rewrite collision")
	game.load_map()
	ck(game.world.get_node("ContinuousFloor").texture.resource_path.ends_with("chapter-thirteen-settled.webp"),"settled physical environment reconstructed after re-entry")
	for a in game.find_children("*","AudioStreamPlayer",true,false):a.stop()
	game.queue_free();await process_frame;quit(1 if fails else 0)
