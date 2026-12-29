extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok: print("PASS "+msg)
	else: failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();await process_frame
	var designs={}
	for id in m.state.data.maps:
		m.state.visit(id);m.state.g.x=2;m.state.g.y=6
		m.load_map();await process_frame
		check(m.world.get_node("Ground") is TileMapLayer,id+" editor-native ground intact")
		var floor=m.world.get_node_or_null("ContinuousFloor")
		var finish_available=ResourceLoader.exists("res://assets/world/dressing/finish-"+("thirteen-tension" if id=="thirteen" else id.replace("_","-"))+".webp")
		var expected_size=Vector2(m.state.map_data().width*72,m.state.map_data().height*72) if finish_available else (Vector2(m.state.map_data().width*48,m.state.map_data().height*48) if id in ["expedition","listening_vault","interstice"] or id.begins_with("astral") or id.begins_with("dark_") else Vector2(960,576))
		check((floor is Sprite2D and floor.texture.get_size()==expected_size) if id not in ["road","clearing","listening_gorge"] else floor==null and m.world.get_node_or_null("OutdoorTerrain")!=null,id+" continuous interior material or original outdoor terrain")
		var decor=m.world.get_node_or_null("FloorDetails/ArtDirection")
		check(decor!=null,id+" authored scene dressing")
		if decor:
			var signature=str(decor.get_meta("art_profile",""));designs[signature]=true
			check(not signature.is_empty() and (decor.get_child_count()>=4 or (id=="interstice" and m.world.get_node("Objects").get_children().filter(func(n):return n is Sprite2D and n.texture!=null and n.texture.resource_path.contains("/ics-")).size()==6) or (id in ["listening_gorge","listening_vault"] and m.world.get_node_or_null("LastCallField")!=null and m.world.get_node("Objects").get_child_count()>=8)),id+" distinct profile and actual environment nodes")
			for anchor in decor.find_children("*","Sprite2D",true,false):
				if anchor.has_meta("decorative_cell"):
					var q=Vector2i(anchor.get_meta("decorative_cell"));var map=m.state.map_data()
					check(not map.walk[q.y*int(map.width)+q.x],id+" solid decorative asset is anchored on a nonwalkable cell")
		var ambient=m.world.get_node_or_null("LivingAtmosphere")
		check(ambient!=null and ambient.get_child_count()>=2,id+" live environmental layers")
		if ambient:
			var before=m.state.g.duplicate(true);var sample=ambient.get_child(0);var initial=sample.position
			await create_timer(.2).timeout
			check(sample.position!=initial,id+" actual atmospheric motion")
			check(m.state.g==before,id+" atmosphere does not change canonical state")
	check(designs.size()==34,"34 unique environmental profiles")
	m.state.new_case();m.state.choose("AWE-004");m.state.visit("road");m.state.g.x=2;m.state.g.y=6;m.load_map();await process_frame
	check(m.partner.visible and m.partner.texture.resource_path.ends_with("AWE-004-front.png"),"visible companion uses actual creature artwork instead of an icon")
	var battle_ids=["relay","reservoir","annex","thirteen"]
	var seen={}
	for id in battle_ids:
		m.state.g.battle=null;m.state.visit(id);m.state.g.x=2;m.state.g.y=6;m.load_map()
		m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.show_battle();await process_frame
		var field=m.battle_layer.get_node_or_null("LocationBattlefield")
		check(field!=null and field is TextureRect,id+" unique real battle arena displayed")
		if field:seen[field.texture.resource_path]=true
	check(seen.size()==4,"all four location-specific battle arenas differ")
	m.queue_free();await process_frame;quit(1 if failures else 0)
