extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.begin_opening();await process_frame
	for i in range(m.opening_shots.size()):m.advance_opening()
	await process_frame
	check(not m.running and is_instance_valid(m.world) and m.shown_map=="reception","opening enters actual reception map before gameplay")
	if not is_instance_valid(m.world) or m.running:
		m.queue_free();await process_frame;quit(1);return
	check(m.opening_layer.name=="ScriptedOpening","actual in-engine cutscene overlay")
	var initial_state=m.state.g.duplicate(true)
	var at:Vector2=m.player.position
	await create_timer(.38).timeout
	check(m.player.position.x>at.x,"recruit walks through actual room")
	check(m.camera.zoom.x>2.0,"directed camera reframes reception")
	check(not m.running,"movement and ordinary interactions locked")
	check(m.field_text.visible_ratio<1.0,"dialogue reveals gradually")
	m.field_next.pressed.emit();await process_frame
	check(m.field_text.visible_ratio==1.0 and m.field_stage==0,"first actual button press reveals full text")
	m.field_next.pressed.emit();await process_frame
	check(m.field_stage==1,"second actual button advances scripted action")
	check(is_instance_valid(m.world.get_node_or_null("Objects/PrologueRhea")),"Rhea staged as world sprite")
	var a=m.world.get_node("Objects/PrologueRhea")
	var x:float=a.position.x
	await create_timer(.38).timeout
	check(a.position.x<x,"Rhea moves across real room")
	m.advance_opening();await process_frame
	check(is_instance_valid(m.world.get_node_or_null("Objects/PrologueSignal")),"clock anomaly staged at canonical prop")
	check(m.state.g==initial_state,"cutscene never changes canonical game state")
	while m.field_stage>=0:m.advance_opening()
	await process_frame
	check(m.running and m.state.position()==Vector2i(5,8) and m.camera.zoom==Vector2(2,2),"clean control handoff at canonical starting tile")
	check(not is_instance_valid(m.world.get_node_or_null("Objects/PrologueRhea")) and is_instance_valid(m.world.get_node_or_null("Objects/Point_rhea-reception")),"temporary actor becomes a real world character")
	check(not m.state.flag("register") and m.state.g.observations.is_empty(),"registration and clue remain playable")
	m.show_title();await process_frame;m.begin_opening()
	for i in range(m.opening_shots.size()):m.advance_opening()
	await process_frame
	m.finish_opening();await process_frame
	check(m.running and m.state.position()==Vector2i(5,8),"skip in mid-animation restores same initial gameplay")
	await create_timer(1.2).timeout
	check(m.running and m.opening_index==-1 and m.shown_map=="reception","cancelled tweens cannot restart opening")
	m.queue_free();await process_frame;quit(1 if failures else 0)
