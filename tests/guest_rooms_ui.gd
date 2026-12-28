extends SceneTree
var failures=0
var checks=0
func check(ok:bool,msg:String):
	checks+=1
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case();m.state.choose("AWE-004")
	var s=m.state
	for room in ["guest04","guest08","guest12"]:
		s.visit(room);s.g.x=10;s.g.y=9;m.load_map();await process_frame
		var map=s.map_data();var primary=map.points[0]
		var surface=m.world.get_node("ContinuousFloor")
		check(surface.texture!=null and surface.texture.resource_path.ends_with("chapter-"+room+".webp"),room+" actual complete authored floor")
		var obj=m.world.get_node("Objects/Point_"+primary.id)
		check(obj is Sprite2D and (obj.texture.resource_path.ends_with("chapter-cassette-recorder.png") if room=="guest08" else obj.texture.resource_path.ends_with(".svg")),room+" actual authored prop art")
		check(m.world.get_node("Ground") is TileMapLayer and m.world.get_node("CollisionFromReference").get_child_count()>0,room+" actual editable world and collision")
		check(m.world.has_node("Objects/Door_hall"),room+" has actual return door")
		await process_frame
		var caption=m.world.get_node("Objects/PortalLabel_hall")
		check(caption.size.x<=84 and caption.position.x+caption.size.x<=m.world.get_node("Objects/Door_hall").position.x-16,room+" return caption stays clear of door")
		var marker=m.world.get_node("Objects/Marker_"+primary.id)
		check(marker.visible,room+" undiscovered clue marker")
		var route=s.route(Vector2i(primary.x,primary.y))
		for d in route.steps:s.step(d.x,d.y)
		m.handle(s.interact(primary.id));await process_frame
		check(m.layer.get_children().any(func(n):return n is TextureRect and n.texture.resource_path.ends_with(".svg")),room+" actual inspect panel loads matching original art")
		m.close_panel();m.refresh_hud();check(not marker.visible,room+" marker clears after record is recovered")
	s.visit("hall");s.g.x=2;s.g.y=6;m.load_map();await process_frame;await process_frame
	for id in ["guest04","guest08","guest12","service"]:
		var caption=m.world.get_node("Objects/PortalLabel_"+id);var door=m.world.get_node("Objects/Door_"+id)
		check(caption.size.x<=60 and abs(caption.position.x+caption.size.x/2-door.position.x)<1.0 and caption.z_index>=2 and caption.position.y<door.position.y,"hall "+id+" compact centered unobstructed plaque")
	s.evidence("clerk");s.evidence("register");s.evidence("broadcast");s.visit("thirteen");s.g.x=5;s.g.y=5;m.load_map();s.interact("occupant")
	m.handle(s.interact("occupant"));await process_frame
	var choice=m.layer.get_children().filter(func(n):return n is Button and n.text=="PRIVATE MESSAGE")
	check(choice.size()==1,"actual witness choice control")
	if not choice.is_empty():choice[0].pressed.emit();await process_frame
	check(s.witness_status().choice=="private","UI commits only valid consent")
	m.close_panel();s.visit("motel");s.g.x=8;s.g.y=5;m.load_map();m.handle(s.interact("clerk"));await process_frame
	check(s.witness_status().reported,"actual Mara dialogue files authorized message")
	m.close_panel();m.show_journal();await process_frame
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("THREE ROOMS, ONE SHELTER")),"completed story appears in actual dossier")
	var bad=s.g.duplicate(true);bad.witnessCase.choice="wrong"
	var f=FileAccess.open("user://invalid-witness.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	check(not s.load_case("user://invalid-witness.json"),"malformed witness choice rejected")
	bad=s.g.duplicate(true);bad.erase("witnessCase")
	f=FileAccess.open("user://old-witness.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	check(s.load_case("user://old-witness.json") and s.witness_status().choice==null,"legacy save defaults safely")
	var rollback_path="user://old-witness-"+str(Time.get_ticks_usec())+".json"
	f=FileAccess.open(rollback_path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	var legacy_bytes=FileAccess.get_file_as_bytes(rollback_path)
	check(s.load_case(rollback_path) and s.save_case(rollback_path),"upgrade old native save to expanded schema")
	check(FileAccess.get_file_as_bytes(rollback_path+".pre-guest-rooms")==legacy_bytes,"byte-exact old save preserved for rollback")
	check(s.save_case(rollback_path) and FileAccess.get_file_as_bytes(rollback_path+".pre-guest-rooms")==legacy_bytes,"subsequent saves do not overwrite rollback")
	m.queue_free();await process_frame
	print("GUEST ROOM UI CHECKS ",checks," FAILURES ",failures);quit(0 if failures==0 else 1)
