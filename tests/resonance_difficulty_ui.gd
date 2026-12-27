extends SceneTree
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(parent,caption:String):
	var b=parent.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(caption))
	check(b.size()==1 and not b[0].disabled,"actual enabled "+caption)
	if b.size()==1 and not b[0].disabled:b[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	var entry=m.title_layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with("FIELD MODE"))
	check(entry.size()==1,"new case exposes recovered difficulty selector")
	if entry.size()!=1:m.queue_free();await process_frame;quit(1);return
	await press(m.title_layer,"FIELD MODE");await press(m.layer,"NARRATIVE")
	await press(m.title_layer,"NEW INVESTIGATION");if m.modal:await press(m.layer,"BEGIN NEW")
	m.finish_opening();await process_frame
	check(m.state.g.difficulty=="Narrative","new case selected difficulty is actual state")
	m.show_menu();await process_frame;await press(m.layer,"FIELD MODE");await press(m.layer,"CRITICAL")
	check(m.state.g.difficulty=="Critical","in-game change updates actual save")
	m.close_panel();m.state.choose("AWE-004");m.state.begin_battle("AWE-010","wild","QA",false);m.show_battle();await process_frame
	m.show_menu();check(m.state.g.battle.difficulty=="Critical" and not m.state.set_difficulty("Standard"),"active encounter cannot be silently reconfigured")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
