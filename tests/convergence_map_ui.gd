extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("guest12");m.state.g.x=10;m.state.g.y=8;m.load_map()
	m.show_menu();await process_frame
	var open=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="LOCAL MAP")
	ck(open.size()==1,"map discoverable in existing field terminal")
	if open.size()==1:open[0].pressed.emit();await process_frame
	ck(m.layer.name=="FieldMapTerminal","real map screen")
	var survey=m.layer.get_node("LocalFieldMap")
	var walk=m.layer.get_node("WalkToMapMark")
	survey.select_target(Vector2i(0,0));await process_frame
	ck(walk.disabled,"blocked destination remains unavailable")
	survey.select_target(Vector2i(11,8));await process_frame
	ck(not walk.disabled and survey.path.size()==1,"valid route preview")
	ck(m.state.position()==Vector2i(10,8),"preview does not move")
	walk.pressed.emit();await create_timer(.7).timeout
	ck(not m.modal and m.state.position()==Vector2i(11,8),"waypoint moves through actual state step")
	m.show_local_map();await process_frame
	ck(m.layer.get_node("LocalFieldMap").survey.position==Vector2i(11,8),"map projection updates")
	m.close_panel()
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.4).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
