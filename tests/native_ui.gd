extends SceneTree
var test_ok=true
func check(ok:bool,label:String):
	if not ok:push_error("UI FAIL "+label);test_ok=false
	else:print("UI PASS: "+label)
func _initialize():call_deferred("run")
func run():
	var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main)
	await process_frame
	check(is_instance_valid(main.title_layer),"actual Godot title screen")
	main.start_case();await process_frame
	check(main.world.get_node("Ground") is TileMapLayer and main.player is Sprite2D and main.camera is Camera2D,"native map/player/camera nodes")
	var old:Vector2=main.player.position
	await main.do_step(Vector2i.RIGHT)
	check(main.state.position()==Vector2i(6,8) and main.player.position==old+Vector2(24,0),"native Tween commits actual movement")
	main.state.g.x=17;main.state.g.y=6;main.load_map();await main.do_step(Vector2i.RIGHT);await process_frame
	check(main.shown_map=="orientation" and main.world.get_meta("sector_id")=="orientation","native portal loads PackedScene")
	main.state.visit("lab");main.state.g.x=10;main.state.g.y=5;main.load_map()
	main.handle(main.state.interact("starter4"));await process_frame
	var btn=main.layer.get_children().filter(func(n):return n is Button and n.text=="BIND PARTNER")[0];btn.pressed.emit();await process_frame
	while main.bond_animating:await create_timer(.1).timeout
	check(main.state.g.party[0].id=="AWE-004" and main.partner.visible,"actual native starter button updates companion")
	main.state.g.x=10;main.state.g.y=8;main.load_map();main.handle(main.state.interact("training"));await process_frame
	var techniques=main.battle_controls.get_children().filter(func(n):return n is Button and n.text=="TECHNIQUES")[0];techniques.pressed.emit();await process_frame
	check(is_instance_valid(main.battle_layer) and main.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("move_id") and n.get_meta("move_id")=="Tessellate").size()==1,"actual native battle technique accessible from command menu")
	var hp=main.state.g.battle.enemy.hp;await main.battle_use("move","Tessellate");await process_frame
	check(main.state.g.battle!=null and main.state.g.battle.enemy.hp<hp and not main.battle_animating,"battle control commits damage and animation")
	main.queue_free();await process_frame;quit(0 if test_ok else 1)
