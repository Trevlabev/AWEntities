extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.g.flags.register=true;m.state.g.flags.orientation=true;m.state.g.orientationEvent={"stage":"legacy","choice":null};m.state.visit("orientation");m.state.g.x=17;m.state.g.y=6;m.load_map()
	m.do_step(Vector2i.RIGHT);await process_frame
	check(m.state.lab_intro_pending() and m.modal and m.layer.name=="BureauSpeakerDialogue","actual lab door triggers staged introduction")
	check(not m.state.choose("AWE-004") and not m.state.step(1,0),"cannot bind or move through active introduction")
	m.advance_page();await create_timer(.5).timeout
	check(m.camera.zoom.x>2.5,"camera closes on actual Whisplet enclosure")
	var specimens=m.field_specimens
	check(specimens.size()==3 and specimens[0].position!=specimens[1].position,"three independently moving contained entities")
	var before=specimens[0].position
	await create_timer(.5).timeout;check(specimens[0].position!=before,"live specimen motion during dialogue")
	m.advance_page();await process_frame;m.advance_page();await process_frame;m.advance_page();await process_frame;m.advance_page();await process_frame;m.advance_page();await process_frame
	check(m.state.g.labIntro=="seen" and not m.modal and m.camera.zoom==Vector2(2,2),"lab reveal completes once and restores control")
	m.state.g.x=10;m.state.g.y=5;m.load_map();m.handle(m.state.interact("starter4"));await process_frame
	var bind=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BIND PARTNER")
	check(bind.size()==1,"real voluntary relation interface")
	if bind.size()==1:bind[0].pressed.emit()
	await create_timer(1.6).timeout
	check(m.screen.find_child("EpisodeTitleReveal",true,false)!=null and m.state.g.party[0].id=="AWE-004","title follows committed voluntary relation")
	await create_timer(2.7).timeout
	check(not m.modal and not m.bond_animating,"title returns to playable world")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	m.queue_free();await process_frame;quit(1 if fails else 0)
