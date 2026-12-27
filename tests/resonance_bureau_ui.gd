extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.show_menu();await process_frame;await process_frame
	check(m.layer.name=="FieldTerminal" and m.layer.get_children().any(func(n):return n.get_script()!=null and n.get_script().resource_path.ends_with("BureauFrame.gd")),"actual terminal uses cohesive Directorate frame")
	var labels=m.layer.find_children("*","Label",true,false)
	check(labels.any(func(n):return n.text.contains("REGISTER WITH PERSONNEL") or n.text.contains("Register with Personnel")),"actual next task displayed in directional menu")
	var items=m.layer.get_children().filter(func(n):return n is Button and n.text=="ALTERED ITEMS")
	check(items.size()==1,"direct artifact access in main field menu")
	items[0].grab_focus();check(m.activate_focused_control(),"focused control activates; controller and E use same route")
	await process_frame
	check(m.layer.name=="AlteredItems","direct menu control opens real inventory")
	m.close_panel();m.show_menu();await process_frame;await process_frame
	var b=m.layer.get_children().filter(func(n):return n is Button and n.text=="RETURN TO FIELD")[0];b.grab_focus();m.activate_focused_control();await process_frame
	check(not m.modal and m.running,"return restores real field control")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if failures else 0)
