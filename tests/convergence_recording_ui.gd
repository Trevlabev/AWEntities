extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("guest08");m.state.g.x=5;m.state.g.y=6;m.load_map()
	m.handle(m.state.interact("story-guest-eight-tape"));m.close_panel();await process_frame
	m.state.g.x=13;m.state.g.y=8;m.handle(m.state.interact("story-guest-eight-screen"));await process_frame
	ck(m.layer.name=="RecordingTrial","authored signal test interface")
	var prompt=m.layer.get_node("RecordingPrompt")
	ck(prompt.size.x<=265 and prompt.size.y<=108 and prompt.get_line_count()>=3,"wrapped and bounded real prompt")
	var choice=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="HOLD SILENCE")
	ck(choice.size()==1,"actual silence button")
	if choice.size()==1:choice[0].pressed.emit();await process_frame
	ck(m.modal and m.state.recording_status()=="unseen" and m.layer.name=="RecordingSilence","no premature record during observation")
	var stop=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="CANCEL TEST")
	ck(stop.size()==1,"explicit safe cancellation")
	if stop.size()==1:stop[0].pressed.emit();await process_frame
	ck(m.state.recording_status()=="unseen","cancelled test cannot forge result")
	m.handle(m.state.interact("story-guest-eight-screen"));await process_frame
	choice=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="HOLD SILENCE")
	if choice.size()==1:choice[0].pressed.emit();await process_frame
	await create_timer(10.5).timeout
	ck(not m.modal and m.state.recording_status()=="armed","actual ten-second observation commits once and changes objective")
	var signal_node=m.world.get_node("Objects/Point_story-guest-eight-screen/RetainedVoice")
	ck(not signal_node.visible,"no fake response before inspection")
	m.handle(m.state.interact("story-guest-eight-screen"));await process_frame
	ck(signal_node.visible and m.state.recording_status()=="observed","actual unpowered television changes")
	m.close_panel();m.state.g.x=5;m.state.g.y=6;m.handle(m.state.interact("story-guest-eight-tape"));await process_frame
	ck(m.state.recording_status()=="filed" and m.layer.find_child("ConversationPortrait",true,false)!=null,"actual emotional Rhea scene")
	m.close_panel();await process_frame
	ck(m.hint.text.contains("documented"),"actual objective follows evidence")
	m.show_journal("observations");await process_frame
	ck(m.layer.find_child("FindingRecording",true,false)!=null,"filed finding is available in real dossier")
	m.close_panel()
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.4).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
