extends Node
# PRIVATE VISUAL QUALIFICATION ENTRYPOINT. Excluded from production presets.
var game:Node
var bridge_callback
func _ready():
	game=load("res://scenes/Main.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	game.start_case()
	bridge_callback=JavaScriptBridge.create_callback(select_view)
	JavaScriptBridge.get_interface("window").aweVisualFixture=bridge_callback
	JavaScriptBridge.eval("window.aweFixtureReady=true")
func select_view(args:Array):
	if args.size()<2:return
	call_deferred("render_view",str(args[0]),str(args[1]))
func render_view(map_id:String,mode:String):
	if not game.state.data.maps.has(map_id):return
	game.state.new_case()
	if map_id!="reception" or mode=="battle":game.state.choose("AWE-004")
	game.state.visit(map_id)
	var map=game.state.map_data()
	var requested=Vector2i(int(map.width)/2,int(map.height)/2)
	if map_id=="reception":requested=Vector2i(5,8)
	var best=Vector2i(2,6);var dist=999
	for y in range(int(map.height)):
		for x in range(int(map.width)):
			var q=Vector2i(x,y)
			var d=absi(q.x-requested.x)+absi(q.y-requested.y)
			if d<dist and game.state.valid_cell(q,map) and game.state.point_at(q).is_empty() and game.state.door_at(q).is_empty():best=q;dist=d
	game.state.g.x=best.x;game.state.g.y=best.y;game.state.g.dir="down"
	game.clear(game.battle_layer);game.battle_layer=null;game.close_panel();game.load_map()
	if mode=="battle":
		game.state.begin_battle("AWE-001","wild","Visual QA",false);game.show_battle()
	elif mode=="journal":
		var p=map.points.filter(func(v):return str(v.id).begins_with("story-quality-"))[0]
		game.state.g.observations.append(p.id);game.show_journal("observations")
	await get_tree().process_frame
	await get_tree().create_timer(.3).timeout
	JavaScriptBridge.eval("window.aweFixtureFrame="+JSON.stringify(map_id+"/"+mode))
