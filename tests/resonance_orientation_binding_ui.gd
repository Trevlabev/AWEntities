extends SceneTree
var fails=0
func check(ok:bool,name:String):
	if ok:print("PASS "+name)
	else:fails+=1;push_error("FAIL "+name)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.visit("lab");m.state.g.x=10;m.state.g.y=5;m.load_map()
	m.handle(m.state.interact("starter4"));await process_frame
	check(m.layer.name=="CompatibilityDossier","starter presents dedicated diegetic compatibility interface")
	check(m.layer.find_child("StarterCombatProfile",true,false)!=null,"actual starter profile previews real stats and technique")
	var bind=m.layer.get_children().filter(func(n):return n is Button and n.text=="BIND PARTNER")[0]
	bind.pressed.emit();await process_frame
	check(m.bond_animating and m.screen.find_child("PartnerBondScene",true,false)!=null,"actual selected partner performs native in-world arrival")
	while m.bond_animating:await create_timer(.1).timeout
	check(m.state.g.party.size()==1 and m.partner.visible,"selected partner committed once and follows recruit")
	check(m.hint.text.contains("training") or m.hint.text.contains("Training"),"HUD directs new recruit to training")
	m.state.visit("road");m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.load_map();m.show_battle();await process_frame
	var before=int(m.state.g.anchors.Standard)
	m.battle_use("bind","Standard",0.0)
	await create_timer(.65).timeout
	check(m.battle_effects.find_child("BindingField*",true,false)!=null,"binding uses live staged resonance field")
	check(m.state.g.battle==null and m.state.g.anchors.Standard==before-1,"one canonical acquisition committed before presentation")
	var timeout=4.8
	while m.battle_animating and timeout>0:
		await create_timer(.1).timeout;timeout-=.1
	check(not m.battle_animating and m.layer.find_child("ConfirmedSpecimen",true,false)!=null,"completed binding displays real confirmed entity")
	check(m.binding_audio.stream!=null and m.binding_audio.stream.resource_path.ends_with("bind-accepted.wav"),"successful acquisition triggers genuine non-musical institutional feedback")
	check(not m.available_music.has("acquire") or m.music_key=="acquire","authorized acquisition soundtrack selected only when supplied")
	check(m.state.g.party.size()==2 and m.state.g.anchors.Standard==before-1,"presentation never grants or spends a second time")
	m.queue_free();await process_frame;quit(1 if fails else 0)
