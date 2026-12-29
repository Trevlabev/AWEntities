extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.g.flags.deployed=true;m.state.g.x=29;m.state.g.y=8;m.load_map();m.handle(m.state.interact("rhea-form"));await process_frame
	check(m.state.point_at(Vector2i(30,8)).is_empty(),"collected physical form no longer blocks traversal")
	m.close_panel()
	for pair in [["AWE-001","Pulse"],["AWE-004","Tessellate"],["AWE-007","Fold"]]:
		m.state.g.party=[m.state.owned_unit(pair[0])];m.state.g.battle=null
		m.state.begin_battle("AWE-037","wild","QA",false);m.show_battle();await process_frame
		var pp=int(m.state.g.party[0].pp.get(pair[1],m.state.data.moves[pair[1]].pp))
		m.battle_use("move",pair[1])
		await create_timer(.32).timeout
		var fx=m.battle_effects.find_child("SignatureTechnique*",true,false)
		check(fx!=null and fx.get_meta("technique","")==pair[1],"unique staged technique is actually rendered: "+pair[1])
		check(int(m.state.g.party[0].pp[pair[1]])==pp-1,"animation leaves canonical PP result unchanged")
		while m.battle_animating:await create_timer(.1).timeout
	m.state.g.battle=null;m.state.g.party=[m.state.owned_unit("AWE-004")];m.state.begin_battle("AWE-001","wild","QA",false);m.show_battle();await process_frame
	m.battle_use("bind","Standard",0.0);await process_frame
	var ev=InputEventKey.new();ev.physical_keycode=KEY_ESCAPE;ev.pressed=true;m._unhandled_input(ev)
	check(m.battle_animating and m.modal,"input remains locked after mechanical success until capture presentation finishes")
	while m.battle_animating:await create_timer(.1).timeout
	m.close_panel();m.state.g.party=[m.state.owned_unit("AWE-004",8)]
	var outcome=m.state.manifest_partner(0);m.show_manifestation(outcome,0,false);await process_frame
	check(m.layer.get_node("AnatomicalMorph").texture is AtlasTexture and m.layer.get_node("PreviousForm").texture.resource_path.ends_with("AWE-004-front.png") and m.layer.get_node("ManifestedForm").texture.resource_path.ends_with("AWE-005-front.png"),"actual evolution uses family-authored geometric morph frames and exact original sprite endpoints")
	var skip=m.layer.get_children().filter(func(n):return n is Button and n.text=="SKIP REVEAL")[0];skip.pressed.emit();await process_frame
	check(m.layer.get_node("ManifestedForm").material==null and m.layer.get_node("ManifestedForm").modulate.a==1 and m.state.g.party[0].id=="AWE-005","skip settles exact committed new appearance without gameplay mutation")
	m.queue_free();await process_frame;quit(1 if fails else 0)
