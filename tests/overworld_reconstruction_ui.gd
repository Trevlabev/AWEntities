extends SceneTree
var failures=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame
	g.start_case();g.state.choose("AWE-004")
	g.state.g.flags.deployed=true
	for id in ["reception","orientation","lab","operations","road","clearing","motel","hall","guest04","guest08","guest12","thirteen"]:
		g.state.visit(id);g.state.g.x=2;g.state.g.y=6;g.load_map();await process_frame
		var obj=g.world.get_node("Objects")
		var before=g.state.g.duplicate(true)
		ck(g.world.has_node("SpatialComposition"),id+" authored architecture and coherent edge geometry")
		for d in g.state.map_data().doors:
			var portal=obj.get_node_or_null("Door_"+d.to)
			ck(portal!=null and portal.has_meta("physical_threshold"),id+" "+d.to+" physical threshold, not floating icon")
		if id in ["road","clearing"]:
			ck(obj.has_node("LandmarkArchitecture"),id+" constructed landscape landmarks")
			ck(not obj.get_node("Door_"+g.state.map_data().doors[0].to).texture.resource_path.ends_with("map-open.png"),id+" outdoor route not a freestanding science fiction door")
		if g.has_method("field_pick_cell"):
			for p in g.state.map_data().points:
				var sprite=obj.get_node_or_null("Point_"+p.id) as Sprite2D
				if sprite==null or not sprite.visible or not g.state.point_available(p.id):continue
				var hit=sprite.to_global(sprite.get_rect().get_center())
				ck(g.field_pick_cell(hit)==Vector2i(p.x,p.y),id+" direct click resolves actual point "+p.id)
				break
		else:ck(false,"field visual hit testing")
		ck(g.state.g==before,id+" visual composition never alters canonical facts")
	g.state.visit("road");g.state.g.x=17;g.state.g.y=6;g.load_map();await process_frame
	await g.do_step(Vector2i.RIGHT);await process_frame
	ck(g.state.g.map=="motel","actual physical access transition enters Motel, no duplicate authority")
	g.queue_free();await process_frame;quit(1 if failures else 0)
