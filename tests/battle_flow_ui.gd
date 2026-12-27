extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func press(m,text:String):
	var found=m.battle_controls.get_children().filter(func(n):return n is Button and n.text==text)
	check(found.size()==1,"real command "+text)
	if not found.is_empty():found[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.load_map();m.show_battle();await process_frame
	check(m.get("battle_controls") is Control,"native battle command surface")
	if not m.get("battle_controls") is Control:m.queue_free();await process_frame;quit(1);return
	var command=m.battle_controls.get_children().filter(func(n):return n is Button and n.text=="TECHNIQUES")[0]
	command.grab_focus();var ev=InputEventKey.new();ev.physical_keycode=KEY_E;ev.pressed=true;m._unhandled_input(ev);await process_frame
	check(m.battle_menu_mode=="techniques","keyboard activates actual focused battle command")
	var b=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("move_id") and n.get_meta("move_id")=="Tessellate")[0]
	check(b.text.contains("Patterned") and b.text.contains("15/15"),"actual technique card shows affinity and PP")
	var preview=m.state.move_details("Tessellate")
	var hp=m.state.g.battle.enemy.hp
	await m.battle_use("move","Tessellate")
	check(hp-m.state.g.battle.enemy.hp==preview.damage,"committed direct damage matches authoritative preview")
	check(m.state.g.party[0].pp.Tessellate==14,"one actual technique costs one PP")
	await press(m,"PROTOCOL")
	check(m.battle_controls.get_children().any(func(n):return n is Button and n.has_meta("move_id") and n.get_meta("move_id")=="Observe"),"research procedure accessible")
	await m.battle_use("move","Observe")
	check(m.state.g.battle.observed,"Observe commits actual protocol flag")
	await press(m,"BIND")
	var anchors=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("anchor_id"))
	check(anchors.size()==5,"all five anchors available for deliberate selection")
	for a in anchors:
		var d=m.state.bind_details(a.get_meta("anchor_id"))
		check(a.text.contains(str(roundi(d.chance*100))+"%") and a.text.contains(str(d.quantity)+"×"),"visible exact chance and inventory "+d.anchor)
	var initial=m.state.g.anchors.duplicate(true)
	var turn=m.state.g.battle.turn
	var harmonic=anchors.filter(func(n):return n.get_meta("anchor_id")=="Harmonic")[0]
	harmonic.pressed.emit();await process_frame
	check(m.selected_anchor=="Harmonic" and m.state.g.anchors==initial and m.state.g.battle.turn==turn,"selection alone never spends anchor or advances turn")
	await m.battle_use("bind","Harmonic",1.0)
	check(m.state.g.battle!=null and m.state.g.anchors.Harmonic==initial.Harmonic-1,"rejected anchor consumes exactly one chosen item")
	check(m.state.g.battle.turn==turn+1,"rejection resolves exactly one counter turn")
	await press(m,"BIND")
	var before=m.state.g.anchors.Standard
	await m.battle_use("bind","Standard",0.0)
	check(m.state.g.battle==null and m.state.g.anchors.Standard==before-1,"successful containment spends one chosen anchor")
	check(m.state.g.party.any(func(p):return p.id=="AWE-001"),"confirmed acquisition reaches actual party")
	check(m.layer.get_children().any(func(n):return n is Label and n.text=="RESONANCE ESTABLISHED"),"actual binding outcome-specific presentation")
	m.close_panel();m.state.recover();m.state.visit("road");m.state.begin_battle("AWE-037","wild","Broadcast Interference",false);m.load_map();m.show_battle();await process_frame
	await press(m,"BIND")
	var attempt=m.battle_controls.get_children().filter(func(n):return n is Button and n.text.begins_with("ATTEMPT"))[0]
	check(attempt.disabled and m.state.bind_details("Standard").hard_block,"actual suppression gate disables binding")
	await m.battle_use("move","Disrupt")
	check(m.state.g.battle!=null and m.state.g.battle.suppressed,"Disrupt fulfills actual suppression protocol")
	await press(m,"BIND")
	attempt=m.battle_controls.get_children().filter(func(n):return n is Button and n.text.begins_with("ATTEMPT"))[0]
	check(not attempt.disabled,"protocol completion enables explicit attempt")
	var before_ui=int(m.state.g.anchors.Standard)
	attempt.pressed.emit()
	attempt.pressed.emit()
	await process_frame
	check(m.state.g.anchors.Standard==before_ui-1,"double press of actual attempt consumes exactly one anchor")
	# A random accepted/rejected binding follows different choreography.
	# Await the actual animation lifecycle, bounded by a firm timeout.
	var timeout=5.5
	while m.battle_animating and timeout>0.0:
		await create_timer(.1).timeout
		timeout-=.1
	check(not m.battle_animating,"actual event completes presentation and unlocks input within 5.5 seconds")
	m.queue_free();await process_frame;quit(1 if failures else 0)
