extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("road");m.state.g.x=25;m.state.g.y=12;m.load_map();await process_frame
	check(m.world.get_node_or_null("FloorDetails/ResonantCrossings")!=null,"actual reflected route rendered in original map")
	m.handle(m.state.interact("traversal-eastern-span"));await process_frame
	var b=m.layer.get_children().filter(func(n):return n is Button and n.text=="ASK MOTIF")
	check(b.size()==1,"actual environmental interaction exposes partner traversal")
	if b.size()==1:b[0].pressed.emit()
	await process_frame
	check(m.state.g.traversal.has("eastern-span"),"actual button commits persistent crossing")
	m.close_panel();await m.do_step(Vector2i.DOWN);await m.do_step(Vector2i.DOWN)
	check(m.state.position()==Vector2i(25,14) and m.player.position==m.foot(m.state.position()),"actual animated world movement crosses new span")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if failures else 0)
