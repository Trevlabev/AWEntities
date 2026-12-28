extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate()
	root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004")
	var scenes={"lab":"lab","road":"road","clearing":"clearing","listening_gorge":"listening-gorge"}
	var paths={}
	for place in scenes:
		m.state.g.battle=null;m.state.visit(place)
		m.state.begin_battle("AWE-001","wild","Standard Environment",false)
		m.load_map();m.show_battle();await process_frame;await process_frame
		var field=m.battle_layer.get_node_or_null("LocationBattlefield")
		var expected="res://assets/encounter/arenas/battle-"+scenes[place]+".webp"
		check(field is TextureRect and field.texture.resource_path==expected,place+" uses the actual authored battlefield")
		check(field.texture.get_size()==Vector2(960,576),place+" source is real 2x battle resolution")
		paths[field.texture.resource_path]=true
		check(m.enemy_view.position.y+m.enemy_view.size.y<=173 and m.ally_view.position.y+m.ally_view.size.y<=172,place+" preserves actor and telemetry layout")
	check(paths.size()==4,"all four locations render distinct battle art")
	m.queue_free();await process_frame
	quit(1 if failures else 0)
