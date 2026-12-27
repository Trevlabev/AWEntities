extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(parent,caption):
	var b=parent.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(caption))
	check(b.size()==1 and not b[0].disabled,"actual enabled control "+caption)
	if b.size()==1 and not b[0].disabled:b[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.party[0].level=8;m.state.g.party[0].xp=13
	m.show_party();await process_frame;await press(m.layer,"DETAILS")
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("ATK") and n.text.contains("SPD")),"profile shows mechanical statistics")
	await press(m.layer,"MANIFEST LATTIX");await press(m.layer,"CANCEL")
	check(m.state.g.party[0].id=="AWE-004","cancel is nonmutating")
	await press(m.layer,"MANIFEST LATTIX");await press(m.layer,"MANIFEST")
	check(m.state.g.party[0].id=="AWE-005" and m.layer.name=="ManifestationPresentation" and m.music_key=="manifestation","confirmed event commits and starts original soundtrack")
	await press(m.layer,"SKIP REVEAL");check(m.layer.get_node("ManifestedForm").modulate.a==1.0,"skip reveals actual form without additional mutation")
	await press(m.layer,"PROFILE")
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("RESONANT LATTICE".capitalize()) or n.text.contains("Resonant Lattice")),"earned second technique on profile")
	m.close_panel();m.state.begin_battle("AWE-037","wild","Harmonic Chamber",false);m.show_battle();await process_frame
	await press(m.battle_controls,"TECHNIQUES")
	var buttons=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("move_id"))
	check(buttons.size()==5 and buttons.any(func(n):return n.get_meta("move_id")=="Resonant Lattice"),"all five usable techniques render including third row")
	for b in buttons:check(b.position.y+b.size.y<=288,"technique stays inside battle viewport")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.8).timeout
	m.queue_free();await process_frame;print("RESONANCE UI FAILURES ",failures);quit(1 if failures else 0)
