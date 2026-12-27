extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame
	game.start_case();game.state.choose("AWE-004");game.state.visit("road");game.load_map();game.state.begin_battle("AWE-001","wild","Choreography QA",false);game.show_battle();await process_frame
	var before=game.state.g.duplicate(true)
	game.battle_fx(Vector2(100,160),Vector2(340,80),Color.WHITE,true,"Standard")
	await create_timer(.12).timeout;await process_frame
	var fx=game.battle_effects.get_node_or_null("AnchorFlight")
	check(fx!=null,"physical anchor in flight")
	if fx:
		check(fx.get_node_or_null("FlightTrail") is Line2D,"trajectory trail is actually rendered")
		check(fx.position.y<lerpf(160,80,(fx.position.x-100)/240),"anchor travels through an arcing trajectory")
	await create_timer(.22).timeout
	check(game.state.g==before,"flight has no game authority")
	game.clear(game.battle_effects);game.battle_effects=Node2D.new();game.battle_layer.add_child(game.battle_effects)
	game.battle_pulse(Vector2(340,80),Color.WHITE,"TEST","Patterned")
	await process_frame
	check(game.battle_effects.find_child("ImpactShards*",true,false)!=null,"impact has a visible differentiated burst")
	await create_timer(.45).timeout
	check(game.state.g==before,"impact has no game authority")
	game.queue_free();await process_frame;quit(1 if fails else 0)
