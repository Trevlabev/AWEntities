extends SceneTree
var ok=true
var checks=0
func check(v:bool,msg:String):
	if not v:ok=false;push_error("UI FAIL "+msg)
	else:checks+=1;print("UI PASS: "+msg)
func press(main,text:String):
	var bs=main.layer.get_children().filter(func(n):return n is Button and n.text==text)
	check(bs.size()==1,"actual panel control "+text)
	if not bs.is_empty():bs[0].pressed.emit()
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004")
	m.state.visit("relay");m.state.g.x=10;m.state.g.y=4;m.load_map();await process_frame
	# Exact coordinates from existing content, select adjacent cells via actual state route.
	var console:Dictionary={}
	for p in m.state.map_data().points:
		if p.id=="relay-calibration":console=p
	m.state.g.x=int(console.x);m.state.g.y=int(console.y)+1
	m.handle(m.state.interact("relay-calibration"));await process_frame
	check(m.state.relay_status().state=="active","console opens array")
	press(m,"CONTINUE");await process_frame
	for id in ["relay-tuner-a","relay-tuner-b","relay-tuner-c"]:
		var point:Dictionary={}
		for p in m.state.map_data().points:
			if p.id==id:point=p
		m.state.g.x=int(point.x);m.state.g.y=int(point.y)+1
		m.handle(m.state.interact(id));await process_frame
		press(m,"PARTNER ISOLATE");await process_frame
		press(m,"CONTINUE");await process_frame
	check(m.state.relay_status().state=="aligned","native partner control aligns actual array")
	for n in m.world.get_node("Objects").get_children():
		if n.has_meta("relay_phase"):check(n.text.ends_with(str(int(m.state.data.relayTarget[int(n.get_meta("relay_phase"))]))),"display phase matches committed state")
	m.state.g.x=int(console.x);m.state.g.y=int(console.y)+1;m.handle(m.state.interact("relay-calibration"));press(m,"CONTINUE");await process_frame
	check(m.state.relay_status().state=="complete" and m.state.g.credits==25,"native console claims exact reward")
	m.state.g.party.append(m.state.owned_unit("AWE-007"));m.show_party();await process_frame
	var buttons=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="SET LEAD")
	check(buttons.size()==1,"actual field party control");buttons[0].pressed.emit();await process_frame
	check(m.state.g.party[0].id=="AWE-007","player selects compatible field lead");press(m,"RETURN")
	m.state.visit("archive");m.state.g.x=15;m.state.g.y=6;m.load_map();await process_frame
	var scanner:Dictionary={}
	for p in m.state.map_data().points:
		if p.id=="annexScanner":scanner=p
	m.state.g.x=int(scanner.x);m.state.g.y=int(scanner.y)+1;m.handle(m.state.interact("annexScanner"));await process_frame;press(m,"CONTINUE")
	check(m.state.flag("annexAccess"),"actual lead opens threshold")
	m.state.visit("annex");m.state.g.x=2;m.state.g.y=6;m.load_map();await process_frame
	check(m.world.find_child("AnnexShutter",true,false).texture==m.texture("annex-shutter-closed"),"closed native shutter")
	m.state.g.flags.annexInscription=true
	for p in m.state.data.annexPlates:m.state.step_annex_plate(Vector2i(p.x,p.y))
	m.refresh_hud()
	check(m.world.find_child("AnnexShutter",true,false).texture==m.texture("annex-shutter-open"),"committed seals render open shutter")
	m.state.g.flags.annexWitness=true;m.state.g.x=16;m.state.g.y=9;m.handle(m.state.interact("annexRecord"));await process_frame
	press(m,"SEAL FOR WITNESSES");await process_frame
	check(m.state.g.annexChoice=="protect" and m.state.flag("annexRecorded"),"native sealed witness choice")
	m.queue_free();await process_frame;print("OPTIONAL UI CHECKS: ",checks);quit(0 if ok else 1)
