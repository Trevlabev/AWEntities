extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case()
	m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.g.flags.astralAccess=true;m.state.visit("astral");m.state.g.x=15;m.state.g.y=17;m.load_map();await process_frame
	check(m.world.get_node("Ground") is TileMapLayer and m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-astral.webp"),"actual editable Astral map renders original floor")
	check(m.world.get_node("Objects/Point_wild109").texture.resource_path.ends_with("AWE-109-front.png"),"Glimph original sprite loaded")
	check(m.world.get_node("Objects/Point_wild110").texture.resource_path.ends_with("AWE-110-front.png"),"Phantaxis original sprite loaded")
	check(m.hint.text.contains("0/2"),"actual objective projects quest progress")
	m.state.g.flags.astralWest=true;m.state.g.flags.astralEast=true;m.refresh_hud();check(m.hint.text.contains("2/2"),"field objective updates after actual flags")
	m.show_journal();await process_frame
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("UNASSIGNED GEOMETRY")),"actual dossier includes discovered expedition")
	m.close_panel();m.state.begin_battle("AWE-109","wild","Astral Plane",false);m.show_battle();await process_frame
	check(m.battle_layer.get_node("LocationBattlefield").texture.resource_path.ends_with("battle-astral.webp"),"actual battle uses original Astral arena")
	check(m.enemy_view.texture is AtlasTexture,"Astral creature alpha-bound battle sprite")
	m.queue_free();await process_frame;print("ASTRAL UI FAILURES ",failures);quit(1 if failures else 0)
