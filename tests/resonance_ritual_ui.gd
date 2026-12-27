extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func click(parent,text):
	var b=parent.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(text))
	check(b.size()==1 and not b[0].disabled,"actual control "+text)
	if b.size()==1 and not b[0].disabled:b[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.deployed=true;m.state.g.x=12;m.state.g.y=8;m.load_map()
	m.handle(m.state.interact("story-punchclock"));await process_frame
	await click(m.layer,"OPEN RITUAL")
	check(m.layer.name=="AlteredItemRitual","actual original ritual interface")
	await click(m.layer,"The employee's signature")
	await click(m.layer,"Record both times")
	await click(m.layer,"Attest the relation")
	check(m.state.g.rituals.clock.bound,"actual completed noncombat relation")
	await click(m.layer,"ALTERED ITEMS")
	check(m.layer.name=="AlteredItems","item is exposed in actual field inventory")
	m.close_panel();m.state.visit("road");m.state.g.x=7;m.state.g.y=8;m.load_map();m.state.interact("mile-zero")
	m.state.g.x=26;m.state.g.y=6;m.load_map();m.handle(m.state.interact("mile-receiver"));await process_frame
	await click(m.layer,"CONSULT INDEX")
	check(m.state.g.rituals.clock.traced and m.state.g.research["AWE-037"].proof.temporal_trace,"actual contextual use files research")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if failures else 0)
