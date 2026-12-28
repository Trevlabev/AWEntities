extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(m,text):
	var buttons=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(text))
	ck(buttons.size()==1 and not buttons[0].disabled,"actual control "+text)
	if buttons.size()==1 and not buttons[0].disabled:buttons[0].pressed.emit()
	await process_frame
func near(m,id):
	var p=m.state.map_data().points.filter(func(q):return q.id==id)[0]
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
		var c=Vector2i(p.x,p.y)+d
		if m.state.valid_cell(c,m.state.map_data()) and m.state.point_at(c).is_empty() and m.state.door_at(c).is_empty():m.state.g.x=c.x;m.state.g.y=c.y;m.load_map();return
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.rival=true;m.state.g.flags.deployed=true
	m.state.visit("motel");near(m,"story-keyrack");m.state.evidence("clerk");m.state.evidence("register")
	m.handle(m.state.interact("story-keyrack"));await process_frame
	await press(m,"OPEN RITUAL");ck(m.layer.name=="KeyRelation","dedicated physical ritual presentation")
	await press(m,"PLACE KEY IN DISH");ck(m.state.g.rituals.key.step==1 and m.layer.get_node_or_null("KeyObject")!=null,"placement persists in actual interface")
	await create_timer(.7).timeout
	await press(m,"RETURN TO FIELD")
	var objects=m.world.get_node("Objects")
	ck(objects.get_node("PhysicalGuestKey").position==objects.get_node("KeyEnamelDish").position,"physical key remains in the actual world dish")
	m.state.visit("hall");near(m,"key-staff-hatch");m.handle(m.state.interact("key-staff-hatch"));await process_frame;await press(m,"CONTINUE")
	ck(m.state.g.rituals.key.step==2,"actual independent corridor reading")
	m.state.visit("motel");near(m,"story-keyrack");m.handle(m.state.interact("story-keyrack"));await process_frame;await press(m,"OPEN RITUAL")
	await press(m,"ATTEST RETURN RELATION")
	ck(m.state.g.rituals.key.bound,"actual attestation")
	await press(m,"ALTERED ITEMS");ck(m.layer.name=="AlteredItems","third record fits real altered item inventory")
	var tabs=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text.begins_with("UNOBSERVED") or b.text=="RETURN RELATION")
	ck(tabs.size()==3 and tabs.all(func(b):return b.position.x+b.size.x<=480),"all three accessible tabs within canvas")
	m.close_panel();m.state.visit("hall");near(m,"key-staff-hatch");m.handle(m.state.interact("key-staff-hatch"));await process_frame;await press(m,"ALIGN STAFF LATCH")
	ck(m.state.flag("keyPassage") and m.world.get_node("Objects/Door_office").texture.resource_path.ends_with("south-open.png"),"world displays opened physical passage")
	await press(m,"CONTINUE")
	var partition=m.world.get_node("Objects/AuthoredPartitions")
	ck(partition.get_children().filter(func(n):return n.get_meta("layout_cell",Vector2i(-1,-1)) in [Vector2i(7,9),Vector2i(7,10)]).all(func(n):return not n.visible),"matching visual partitions cleared")
	m.state.visit("lab");near(m,"rival");m.state.g.rheaEvaluation="won";m.handle(m.state.interact("rival"));await process_frame
	for i in range(10):
		if m.layer.name=="RheaPersonalChoice":break
		m.advance_page();await process_frame
	ck(m.layer.name=="RheaPersonalChoice","real Rhea personal decision rendered")
	await press(m,"I WANT TO HELP PEOPLE")
	ck(m.state.g.rheaMotivation=="help","personal choice through actual rendered conversation UI")
	m.close_panel();m.state.visit("road");near(m,"wild13")
	# Actual field HUD feature, not a direct state injection of the preparation.
	m.refresh_hud();m.observation_button.pressed.emit();await process_frame
	ck(m.layer.name=="FieldPhenomenon","actual field observation control")
	await press(m,"OBSERVE WITH PARTNER");ck(m.state.g.fieldReadings.has("road:wild13"),"actual recorded observation")
	await press(m,"APPROACH");ck(m.state.g.battle.scanned and m.state.protocol_ready(),"actual battle receives mapped field preparation")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.5).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
