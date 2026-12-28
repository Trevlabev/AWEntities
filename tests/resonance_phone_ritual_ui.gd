extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(m,text:String):
	var b=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(text))
	check(b.size()==1 and not b[0].disabled,"actual control "+text)
	if b.size()==1 and not b[0].disabled:b[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.merge({"register":true,"orientation":true,"training":true,"deployed":true},true)
	m.state.g.observations=["story-punchclock","story-quality-misdirected-mail","call"];m.state.g.orientationDebrief="witness"
	m.state.visit("orientation");m.state.g.x=14;m.state.g.y=5;m.load_map();m.handle(m.state.interact("call"));await process_frame
	check(m.layer.name=="AttendancePhoneRecord","original evidence artwork integrated into actual observation")
	await press(m,"OPEN RITUAL");await press(m,"A voice is not an identity");await press(m,"Retain both observations");await press(m,"Attest the voice relation")
	check(m.state.g.rituals.phone.bound,"phone relationship commits through actual buttons")
	await press(m,"ALTERED ITEMS");check(m.layer.name=="AlteredItems","actual multi-item collection")
	check(m.layer.find_children("*","Button",true,false).any(func(n):return n.text=="UNLISTED EXTENSION"),"second item selectable beside chronal index")
	m.close_panel();m.state.visit("hall");m.state.g.x=6;m.state.g.y=5;m.state.evidence("clerk");m.state.evidence("register");m.load_map();m.handle(m.state.interact("broadcastClue"));await process_frame
	# First complete the newly authored radio scene; the original ritual is still exposed.
	for page in range(16):
		if m.layer.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("CONSULT EXTENSION")):break
		m.advance_page();await process_frame
	await press(m,"CONSULT EXTENSION")
	check(m.state.g.rituals.phone.traced and m.state.g.research["AWE-063"].proof.voice_trace,"actual trace appears without consuming anchor")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
