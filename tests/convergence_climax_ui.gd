extends SceneTree
var fails=0
func ck(v:bool,msg:String):
	if v:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.evidence("clerk");m.state.evidence("register");m.state.evidence("broadcast");m.state.visit("thirteen");m.state.g.x=14;m.state.g.y=8;m.state.g.flags.spoke=true;m.load_map()
	m.show_case_findings();await process_frame
	ck(m.layer.name=="CaseFindings","actual evidence panel")
	ck(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("NOT YET FILED")),"undiscovered findings have instructions not spoilers")
	m.close_panel()
	m.state.g.observations.append_array(["story-guest-four-card","story-guest-four-case","story-guest-eight-tape","story-guest-eight-screen","story-guest-twelve-bird","story-guest-twelve-meal"])
	m.state.g.attachmentTrial="filed";m.state.g.recordingTrial={"stage":"filed","stimulus":"silence"};m.state.g.antechamber="filed"
	m.state.begin_battle("AWE-064","boss","Broadcast Interference",true);m.state.g.battle.phase=2;m.state.g.battle.observed=true;m.state.g.battle.synced=true;m.show_battle();m.render_battle_controls("protocol");await process_frame
	var buttons=m.battle_layer.find_children("*","Button",true,false).filter(func(n):return n.get_meta("carrier_protocol",false))
	ck(buttons.size()==1 and not buttons[0].disabled,"actual separation control exposed only with committed prerequisites")
	if buttons.size()==1:buttons[0].pressed.emit()
	for i in range(180):
		if not m.battle_animating:break
		await create_timer(.02).timeout
	ck(m.state.flag("carrierSeparated") and m.state.g.battle==null,"carrier animation resolves authoritative result once")
	m.close_panel();m.state.g.x=14;m.state.g.y=8
	m.handle(m.state.interact("resolve"));await process_frame
	ck(m.layer.name=="SanctuaryResolution","dedicated resolution decision UI")
	var opts=m.layer.find_children("*","Button",true,false)
	ck(opts.any(func(b):return b.text=="SECURE CONTAINMENT") and opts.any(func(b):return b.text=="INFORMED STABILIZATION") and opts.any(func(b):return b.text=="COOPERATIVE SANCTUARY"),"three actual actions")
	var secure=opts.filter(func(b):return b.text=="SECURE CONTAINMENT")
	if secure.size()==1:secure[0].pressed.emit();await process_frame
	ck(m.state.g.decision=="secure" and m.state.flag("securedSanctuary"),"secure selection actually committed")
	m.close_panel();m.state.visit("operations");m.state.g.x=14;m.state.g.y=7;m.load_map();m.handle(m.state.interact("certify"));await process_frame
	ck(m.state.g.completed and m.world.get_node("Objects/Point_rhea-closing").visible,"certification reveals final Rhea scene")
	m.close_panel();m.state.g.x=12;m.state.g.y=6;m.handle(m.state.interact("rhea-closing"));await process_frame
	for i in range(2):m.advance_page();await process_frame
	ck(m.layer.name=="ClosingChoice","three-response outro")
	var choice=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="WE FIGURED IT OUT")
	if choice.size()==1:choice[0].pressed.emit();await process_frame
	ck(m.state.g.closingChoice=="figured","actual closing button commits")
	m.close_panel()
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.4).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
