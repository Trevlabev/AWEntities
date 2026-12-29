extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.visit("lab");m.state.g.x=10;m.state.g.y=6;m.load_map();await process_frame
	var expected=m.state.map_data().duplicate(true)
	var objects=m.world.get_node("Objects")
	var pods=[]
	for p in expected.points:
		if p.kind!="pod":continue
		var pod=objects.get_node("Point_"+p.id)
		var ent=pod.get_node_or_null("Specimen_"+p.id)
		check(ent is Sprite2D,"visible specimen is physically nested within pod "+p.id)
		if not ent is Sprite2D:continue
		pods.append(ent)
		check(ent.region_enabled and ent.region_rect.size.x>0 and ent.region_rect.size.y>0,"trimmed silhouette region "+p.id)
		var extent=ent.region_rect.size*ent.scale
		check(extent.x<=72 and extent.y<=80 and ent.position.y< -55 and ent.position.y> -135,"specimen fits actual clear glass "+p.id)
		check(pod.get_node_or_null("GlassVeil") is Polygon2D and not ent.show_behind_parent,"glass renders after specimen "+p.id)
		check(ent.visible and ent.get_meta("specimen")==p.entity,"correct live starter identity "+p.id)
	check(m.world.has_node("FloorDetails/CompatibilityArchitecture"),"authored laboratory architecture integrated")
	check(pods.size()==3,"three live starter silhouettes")
	if pods.size()!=3:
		m.queue_free();await process_frame;quit(1);return
	var pos=pods[0].position;await create_timer(.45).timeout
	check(pods[0].position!=pos,"actual subtle creature idle motion")
	check(m.state.map_data()==expected,"presentation does not change canonical spatial data")
	var route=m.state.route(Vector2i(10,4));check(not route.is_empty() and route.point.entity=="AWE-004","canonical starter destination stays accessible")
	check(m.state.choose("AWE-004"),"selected starter through canonical state");m.load_map();await process_frame
	var chosen=m.world.get_node("Objects/Point_starter4/Specimen_starter4")
	check(not chosen.visible,"assigned specimen removed from its pod")
	check(m.world.get_node("Objects/Point_starter1/Specimen_starter1").visible and m.world.get_node("Objects/Point_starter7/Specimen_starter7").visible,"other specimens retained")
	m.state.g.party.append(m.state.owned_unit("AWE-022"));m.state.set_field_lead(1);m.load_map();await process_frame
	check(not m.world.get_node("Objects/Point_starter4/Specimen_starter4").visible,"assigned pod stays empty after lead switch")
	check(m.camera.zoom==Vector2(2,2),"normal map camera reliably restored")
	m.queue_free();await process_frame;quit(1 if failures else 0)
