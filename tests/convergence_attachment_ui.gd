extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func near(m,id):
	var p=m.state.map_data().points.filter(func(v):return v.id==id)[0]
	m.state.g.x=int(p.x)-1;m.state.g.y=int(p.y)
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("guest04");near(m,"story-guest-four-card");m.load_map()
	m.handle(m.state.interact("story-guest-four-card"));await process_frame
	var pickup=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="CARRY POSTCARD")
	check(pickup.size()==1,"actual optional pickup at writing desk")
	if pickup.size()==1:pickup[0].pressed.emit();await process_frame
	check(m.attachment_carry and m.state.attachment_status()=="unseen" and is_instance_valid(m.player.get_node_or_null("CarriedPostcard")),"visible uncommitted carry")
	check(not m.world.get_node("Objects/Point_story-guest-four-card").visible,"card leaves table while carried")
	near(m,"story-guest-four-case");m.handle(m.state.interact("story-guest-four-case"));await process_frame
	var btn=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="PLACE IT IN THE POCKET")
	check(btn.size()==1,"actual physical test offered after examination")
	if btn.size()==1:btn[0].pressed.emit();await process_frame
	var objs=m.world.get_node("Objects")
	check(not m.attachment_carry and m.state.attachment_status()=="placed" and not objs.get_node("Point_story-guest-four-card").visible and objs.get_node("DisplacedPostcard").visible,"actual postcard relocates visually")
	m.close_panel();m.state.visit("hall");m.state.visit("guest04");near(m,"story-guest-four-card");m.load_map();await process_frame
	objs=m.world.get_node("Objects")
	check(objs.get_node("Point_story-guest-four-card").visible and not objs.get_node("DisplacedPostcard").visible and objs.get_node("RestoredPostcardSignal").visible,"actual room restoration visible after return")
	m.handle(m.state.interact("story-guest-four-card"));await process_frame
	check(m.world.find_child("CinematicRhea",true,false)!=null and m.layer.find_child("ConversationPortrait",true,false)!=null,"Rhea enters actual authored comparison")
	m.close_panel();m.state.visit("motel");near(m,"clerk");m.load_map();m.handle(m.state.interact("clerk"));await process_frame
	check(m.layer.find_child("SpeakerSprite",true,false).texture.resource_path.contains("mara-"),"actual original Mara speaker frame")
	m.advance_page();await create_timer(1.0).timeout
	check(m.world.find_child("Point_clerk",true,false).texture.resource_path.contains("mara-concern"),"actual Mara action closes on authored key pose")
	m.close_panel();await process_frame
	check(m.world.find_child("Point_clerk",true,false).texture.resource_path.contains("map-mara"),"actor position and pose restore after scene")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	m.queue_free();await process_frame;quit(1 if fails else 0)
