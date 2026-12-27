extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("road");m.state.g.x=3;m.state.g.y=7;m.load_map();await process_frame
	check(m.world.get_node_or_null("Objects/FieldRhea")!=null and m.world.get_node_or_null("Objects/RheaFieldForm")!=null,"actual field NPC and folded form rendered")
	m.handle(m.state.interact("rhea-field"));await process_frame
	check(m.layer.get_node_or_null("ConversationPortrait")!=null,"field Rhea uses high-detail speaker portrait")
	m.close_panel();m.state.g.x=29;m.state.g.y=8;m.load_map();m.handle(m.state.interact("rhea-form"));await process_frame
	check(m.state.g.rheaCase.found,"actual environmental record discovered")
	m.close_panel();m.state.g.x=3;m.state.g.y=7;m.load_map();m.handle(m.state.interact("rhea-field"));await process_frame
	var b=m.layer.get_children().filter(func(n):return n is Button and n.text=="AUTHORIZE SEALED COPY")
	check(b.size()==1,"actual consent-led choice accessible")
	if b.size()==1:b[0].pressed.emit()
	await process_frame
	check(m.state.g.rheaCase.choice=="sealed" and m.layer.get_node_or_null("ConversationPortrait")!=null,"actual choice commits and presents authored dialogue")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if failures else 0)
