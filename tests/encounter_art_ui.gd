extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.load_map();m.show_battle();await process_frame
	for affinity in m.state.data.affinity.types+["Neutral","Broadcast","Resonance"]:
		var t=m.encounter_asset("vfx",affinity)
		check(t!=null and t.get_size()==Vector2(256,256),"actual distinct texture "+affinity)
	for id in ["Standard","Harmonic","Isolation","Dimensional","Material","Case"]:
		var t=m.encounter_asset("anchor",id);check(t!=null and t.get_size()==Vector2(256,256),"actual physical artifact "+id)
	m.render_battle_controls("bind");await process_frame;await process_frame
	check(m.battle_controls.get_node_or_null("SelectedAnchorArtifact") is TextureRect and m.battle_controls.get_node_or_null("AnchorCaseArtifact") is TextureRect,"physical selected artifact and case rendered in containment interface")
	for n in m.battle_controls.get_children():
		if n is Button and n.has_meta("anchor_id"):
			check(n.icon.resource_path.ends_with("anchor-"+str(n.get_meta("anchor_id")).to_lower()+".png"),"anchor button actually uses new physical art")
	var before=m.state.g.anchors.Standard
	m.battle_fx(Vector2(10,20),Vector2(40,50),Color.WHITE,true,"Standard")
	await process_frame
	check(m.battle_effects.find_child("anchor_Standard",true,false) is Sprite2D,"actual moving anchor flight uses physical sprite")
	await create_timer(.3).timeout
	check(m.state.g.anchors.Standard==before,"visual flight alone cannot spend inventory")
	m.clear(m.battle_effects);m.battle_effects=Node2D.new();m.battle_layer.add_child(m.battle_effects)
	m.battle_fx(Vector2(10,20),Vector2(30,40),Color.WHITE,false,"Patterned");await process_frame
	check(m.battle_effects.find_child("vfx_Patterned",true,false) is Sprite2D,"actual differentiated technique flight")
	await create_timer(.3).timeout
	m.queue_free();await process_frame;quit(1 if failures else 0)
