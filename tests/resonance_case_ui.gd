extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.show_journal();await process_frame
	var board=m.layer.get_children().filter(func(n):return n is Button and n.text=="CASE BOARD")
	check(board.size()==1,"actual case file exposes board")
	if board.size()==1:board[0].pressed.emit()
	await process_frame
	check(m.layer.name=="CaseTheoryBoard","actual board with evidence and conclusions")
	var choice=m.layer.get_children().filter(func(n):return n is Button and n.text=="PROTECTIVE THRESHOLD")[0];check(choice.disabled,"unknown evidence disables early filing")
	m.state.evidence("clerk");m.state.evidence("register");m.state.evidence("broadcast");m.show_case_theory("00-13");await process_frame
	choice=m.layer.get_children().filter(func(n):return n is Button and n.text=="PROTECTIVE THRESHOLD")[0];check(not choice.disabled,"actual three-evidence state unlocks filing")
	choice.pressed.emit();await process_frame
	check(m.state.g.caseTheories["00-13"].conclusion=="protective" and m.layer.get_children().any(func(n):return n is Button and n.text.begins_with("FILED / PROTECTIVE")),"actual submission and visible filed state")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if failures else 0)
