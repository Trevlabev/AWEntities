extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(parent,caption):
	var b=parent.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(caption))
	check(b.size()==1,"actual control "+caption)
	if b.size()==1:b[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.reserve.append(m.state.owned_unit("AWE-007"));m.show_party();await process_frame
	await press(m.layer,"XP SHARE: ON");check(not m.state.g.xpShare,"visible XP share toggles off")
	await press(m.layer,"XP SHARE: OFF");check(m.state.g.xpShare,"visible XP share toggles on")
	await press(m.layer,"DETAILS")
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains(str(m.state.g.party[0].specimen_id))),"profile exposes stable specimen identity")
	check(m.layer.find_children("*","Button",true,false).any(func(n):return n.text.contains("Tessellate") and n.text.contains("PP")),"actual detail screen displays owned techniques")
	await press(m.layer,"BACK");await press(m.layer,"RESERVE");await press(m.layer,"Facet")
	await press(m.layer,"MOVE TO PARTY");await press(m.layer,"ADD TO EMPTY SLOT")
	check(m.state.g.party.size()==2 and m.state.g.reserve.is_empty(),"actual reserve UI moves selected partner")
	m.close_panel();m.state.visit("road");m.state.g.x=10;m.state.g.y=6;m.load_map();m.state.begin_battle("AWE-037","wild","Broadcast Interference",false);m.show_battle();await process_frame
	check(m.battle_layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("GATHER RESONANCE")),"actual battle telegraph displays enemy plan")
	m.queue_free();await process_frame;print("PARTY TACTICS UI FAILURES ",failures);quit(1 if failures else 0)
