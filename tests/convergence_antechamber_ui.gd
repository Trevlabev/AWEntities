extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("guest12");m.state.g.x=5;m.state.g.y=7;m.load_map()
	var alcove=m.world.get_node("FloorDetails/RememberedAlcove")
	var prop=m.world.get_node("Objects/Point_guest12-memory")
	ck(not alcove.visible and not prop.visible,"unrevealed chamber and memories not rendered")
	m.handle(m.state.interact("story-guest-twelve-meal"));m.close_panel();m.state.g.x=13;m.state.g.y=5
	m.handle(m.state.interact("story-guest-twelve-bird"));await process_frame
	var c=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="SAVE THREE PLACES")
	ck(c.size()==1,"actual relationship response")
	if c.size()==1:c[0].pressed.emit();await process_frame
	ck(alcove.visible and prop.visible and m.state.g.antechamber=="open","physical alcove opens in actual world")
	m.close_panel();m.state.g.x=14;m.state.g.y=4;m.do_step(Vector2i.UP);await create_timer(.3).timeout
	ck(m.state.position()==Vector2i(14,3),"real Main movement enters new space")
	m.handle(m.state.interact("guest12-memory"));await process_frame
	ck(m.state.g.antechamber=="filed","quiet emotional finding")
	m.close_panel();m.show_journal("observations");await process_frame
	ck(m.layer.find_child("FindingAntechamber",true,false)!=null,"finding in dossier")
	m.close_panel();for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.4).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
