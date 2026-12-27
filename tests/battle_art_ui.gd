extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.load_map();m.show_battle();await process_frame;await process_frame
	check(m.enemy_view.size.x>=160 and m.ally_view.size.x>=160 and m.enemy_view.position.y>=m.battle_layer.get_node("enemy-telemetry").position.y+m.battle_layer.get_node("enemy-telemetry").size.y-2 and m.enemy_view.position.y+m.enemy_view.size.y<=173 and m.ally_view.position.y+m.ally_view.size.y<=172,"unobscured creature stage and combat telemetry")
	check(m.ally_view.texture is AtlasTexture and m.enemy_view.texture is AtlasTexture,"battle views use complete alpha-bounded artwork instead of empty square margins")
	for name in ["incident-header","enemy-telemetry","ally-telemetry"]:
		var art=m.battle_layer.get_node_or_null(name)
		check(art is TextureRect and art.texture!=null and art.texture.get_width()>=art.size.x*2,"original high-resolution live instrument "+name)
	var command=m.battle_controls.get_node_or_null("command-deck")
	check(command is TextureRect and command.size==Vector2(480,100),"authored command deck")
	var buttons=m.battle_controls.get_children().filter(func(n):return n is Button)
	check(buttons.size()>=11 and buttons.all(func(n):return n.icon!=null),"direct techniques and primary real commands have dedicated glyphs")
	m.render_battle_controls("log");await process_frame
	check(m.battle_controls.get_children().any(func(n):return n is ScrollContainer),"expandable operations log supports actual scroll")
	m.render_battle_controls("bind");await process_frame;await process_frame
	check(m.battle_controls.get_node_or_null("containment-deck") is TextureRect and m.battle_controls.get_node_or_null("containment-reticle") is TextureRect,"distinct native containment instrument and centered reticle")
	check(m.battle_ally_health.position.y+m.battle_ally_health.size.y<=m.battle_controls.get_node("containment-deck").position.y,"health remains fully visible in binding mode")
	var anchors=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("anchor_id"))
	check(anchors.size()==5 and anchors.all(func(n):return n.icon!=null),"five unique anchor instruments")
	check(m.battle_controls.get_children().any(func(n):return n is Label and n.text==str(roundi(m.state.bind_chance(m.selected_anchor)*100))+"%"),"large live probability matches state")
	await m.battle_use("bind","Standard",0.0)
	check(m.layer.get_node_or_null("result-plate") is TextureRect and m.layer.get_node_or_null("ConfirmedSpecimen") is TextureRect,"confirmed acquisition uses dedicated native specimen report")
	check(m.state.g.party.any(func(n):return n.id=="AWE-001"),"report only follows actual acquisition")
	m.queue_free();await process_frame;quit(1 if failures else 0)
