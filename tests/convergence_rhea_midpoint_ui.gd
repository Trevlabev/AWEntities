extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.visit("hall");m.state.g.x=16;m.state.g.y=7;m.state.g.flags.deployed=true;m.load_map()
	var actor=m.world.get_node("Objects/Point_rhea-midpoint")
	ck(not actor.visible,"Rhea absent until case evidence available")
	m.state.evidence("clerk");m.state.evidence("register");m.state.evidence("broadcast");m.refresh_hud()
	ck(actor.visible and actor.get_node("MidpointSignal").visible,"Rhea arrives within actual corridor")
	m.handle(m.state.interact("rhea-midpoint"));await process_frame
	ck(m.layer.find_child("ConversationPortrait",true,false)!=null,"actual staged discussion")
	for i in range(3):m.advance_page();await process_frame
	ck(m.layer.name=="RheaMidpointChoice","three authored responses")
	var option=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="WE NEED BOTH")
	ck(option.size()==1,"visible actionable response")
	if option.size()==1:option[0].pressed.emit();await process_frame
	ck(m.state.g.midpointChoice=="uncertain" and m.layer.name=="BureauSpeakerDialogue","chosen uncertainty influences Rhea response")
	m.close_panel();await process_frame
	ck(not m.modal and not actor.get_node("MidpointSignal").visible,"returns to field without repeated objective")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.5).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
