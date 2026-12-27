extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();await process_frame
	check(m.hud.get_node_or_null("CaseFileButton") is Button,"touch-accessible case file in field HUD")
	check(m.hud.get_node_or_null("PartyButton") is Button,"touch-accessible party in field HUD")
	await m.do_step(Vector2i.RIGHT);await create_timer(.75).timeout
	var restored=State.new();check(restored.load_case() and restored.position()==m.state.position(),"idle walk commits an actual autosave")
	m.state.choose("AWE-004");m.state.g.x=12;m.state.g.y=8;m.load_map();m.handle(m.state.interact("story-punchclock"));await process_frame;m.close_panel()
	var before=m.state.g.duplicate(true)
	m.show_journal();await process_frame
	check(m.layer.get_node_or_null("JournalTabs")!=null,"real dossier navigation tabs")
	if m.layer.has_node("JournalTabs"):
		var tabs=m.layer.get_node("JournalTabs")
		tabs.get_node("Observations").pressed.emit();await process_frame;await process_frame
		check(m.layer.find_children("Observation_story-punchclock","PanelContainer",true,false).size()==1,"discovered observation is visible exactly once")
		check(m.layer.find_children("Observation_story-quality-misdirected-mail","PanelContainer",true,false).is_empty(),"undiscovered observation is not exposed")
		m.layer.get_node("JournalTabs/Entities").pressed.emit();await process_frame;await process_frame
		check(m.layer.find_children("Entity_AWE-004","PanelContainer",true,false).size()==1,"known field partner entity dossier")
		check(m.layer.find_children("Entity_AWE-007","PanelContainer",true,false).is_empty(),"unseen entity remains absent")
	check(m.state.g==before,"dossier navigation is read-only")
	m.queue_free();await process_frame;quit(1 if failures else 0)
