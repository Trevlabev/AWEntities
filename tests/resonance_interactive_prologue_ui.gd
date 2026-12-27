extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.g.flags.register=true;m.state.visit("orientation");m.state.g.x=10;m.state.g.y=5;m.load_map();m.handle(m.state.interact("briefing"));await process_frame
	check(m.world.find_child("SceneEventDirector",true,false)!=null,"actual briefing initializes reusable world scene director")
	check(m.layer.find_child("ConversationPortrait",true,false)!=null,"actual high-detail Vale portrait")
	var sprite=m.layer.find_child("SpeakerSprite",true,false)
	check(sprite!=null and sprite.texture.resource_path.contains("/actors/vale-"),"actual distinct Vale speech asset")
	for i in range(5):m.advance_page();await process_frame
	check(m.world.find_child("CinematicRhea",true,false)!=null,"Rhea physically arrives in actual map")
	await create_timer(.4).timeout
	check(m.camera.zoom.x>2.0,"actual camera reframes the authored incident")
	m.close_panel();await process_frame;check(m.camera.zoom==Vector2(2,2),"on close restores gameplay camera")
	m.state.g.x=14;m.state.g.y=5;m.load_map();m.handle(m.state.interact("call"));await process_frame
	check(m.layer.name=="OrientationResponse","actual cinematic player response surface")
	var choice=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="TRACE THE VOICE")
	check(choice.size()==1,"real two-way response button")
	if choice.size()==1:choice[0].pressed.emit();await process_frame
	check(m.state.g.orientationEvent.stage=="responding","choice committed to state")
	check(m.world.find_child("OrientationTargetSignal",true,false).visible,"new actual world target responds to player choice")
	m.state.g.x=16;m.state.g.y=6;m.load_map();m.handle(m.state.interact("story-quality-empty-queue"));await process_frame
	check(m.state.g.orientationEvent.stage=="ready","real environmental interaction advances chosen response")
	m.close_panel();m.state.g.x=10;m.state.g.y=5;m.load_map();m.handle(m.state.interact("briefing"));await process_frame
	check(m.state.flag("orientation") and m.layer.find_child("ConversationPortrait",true,false)!=null,"actual closing scene grants clearance")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
