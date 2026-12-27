extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.g.x=7;m.state.g.y=6;m.state.register_recruit("Marlow");m.state.g.x=17;m.state.g.y=6;m.load_map()
	m.do_step(Vector2i.RIGHT);await process_frame
	check(m.state.elevator_in_transit() and m.layer.name=="ElevatorTransit","actual movement enters the directed elevator")
	check(m.layer.find_child("FloorDesignation",true,false)!=null and m.layer.find_child("LeftDoor",true,false)!=null,"original cab and independent door panels")
	var reflect=m.layer.find_child("Inspect_reflection",true,false);reflect.pressed.emit();await process_frame
	check(m.state.g.elevatorEvent.observations.has("reflection") and m.layer.find_child("MirrorReflection",true,false).modulate.a>0.0,"actual interaction and discrepant reflection")
	m.close_panel();check(m.modal and m.state.elevator_in_transit(),"ordinary close cannot bypass transit")
	var button=m.layer.find_child("ExitElevator",true,false);button.pressed.emit();await create_timer(.5).timeout
	check(m.layer.find_child("LeftDoor",true,false).position.x<0 and m.state.elevator_in_transit(),"doors animate before committing arrival")
	await create_timer(.9).timeout
	check(not m.modal and not m.state.elevator_in_transit() and m.state.g.map=="orientation","actual arrival and return to gameplay")
	m.state.g.x=10;m.state.g.y=5;var r=m.state.interact("briefing")
	check(r.pages[0].text.contains("reflection"),"prior observation influences Vale dialogue")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	m.queue_free();await process_frame;quit(1 if fails else 0)
