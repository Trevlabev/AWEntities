extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.g.flags.register=true;m.state.visit("orientation");m.state.g.x=10;m.state.g.y=5;m.load_map();await process_frame
	var signal_display=m.world.get_node_or_null("Objects/AttendancePhoneSignal")
	check(signal_display!=null and not signal_display.visible,"telephone is inactive before briefing")
	m.handle(m.state.interact("briefing"));await process_frame
	check(signal_display.visible,"committed briefing activates actual telephone prop")
	m.close_panel();m.state.g.x=14;m.state.g.y=5
	m.handle(m.state.interact("call"));await process_frame
	check(not signal_display.visible,"investigated telephone ceases attention signal")
	var choice=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="COUNT THE ROOM")[0];choice.pressed.emit();await process_frame
	m.state.g.x=4;m.state.g.y=5;m.state.interact("story-notice");m.state.g.x=10;m.state.g.y=5;m.state.interact("briefing")
	m.close_panel();m.state.visit("reception");m.state.g.x=13;m.state.g.y=7;m.state.interact("story-punchclock");m.state.g.x=2;m.state.g.y=5;m.state.interact("story-quality-misdirected-mail")
	m.state.visit("orientation");m.state.g.x=10;m.state.g.y=5;m.load_map();m.handle(m.state.interact("briefing"));await process_frame
	check(m.layer.name=="AttendanceCase","actual in-engine optional opening case layout")
	var witness=m.layer.get_children().filter(func(n):return n is Button and n.text=="SHARE THE WITNESS RECORD")
	check(witness.size()==1,"actual consent-led witness decision accessible")
	if witness.size()==1:witness[0].pressed.emit();await process_frame
	check(m.state.g.orientationDebrief=="witness" and m.layer.find_child("ConversationPortrait",true,false)!=null,"committed choice launches Vale's original dialogue")
	m.close_panel();m.show_journal();await process_frame
	check(m.layer.find_child("DossierScroll",true,false)!=null,"case remains inspectable in journal")
	m.queue_free();await process_frame;quit(1 if fails else 0)
