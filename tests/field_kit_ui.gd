extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func find_button(parent,meta,value):
	for b in parent.find_children("*","Button",true,false):
		if b.has_meta(meta) and b.get_meta(meta)==value:return b
	return null
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.party[0].hp-=8;m.show_menu();await process_frame
	var kit=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="FIELD KIT")
	check(kit.size()==1,"main menu exposes field kit")
	kit[0].pressed.emit();await process_frame
	var use=find_button(m.layer,"supply_id","salve")
	check(use!=null and not use.disabled,"actual field use button valid")
	check(m.layer.find_children("*","TextureRect",true,false).size()==3,"three original item artworks loaded")
	use.pressed.emit();await process_frame
	check(m.state.g.supplies.salve==1 and m.state.g.party[0].hp==m.state.g.party[0].maxHp,"actual field use commits one item")
	check(find_button(m.layer,"supply_id","salve").disabled,"full health refuses second use")
	check(find_button(m.layer,"requisition_id","salve").disabled,"inaccessible purchase disabled")
	m.close_panel();m.state.visit("road");m.state.g.x=10;m.state.g.y=6;m.load_map();m.state.begin_battle("AWE-037","wild","Broadcast Interference",false);m.show_battle();await process_frame
	var command=m.battle_controls.get_children().filter(func(b):return b is Button and b.text=="FIELD KIT")
	check(command.size()==1,"actual battle grid exposes field kit")
	command[0].pressed.emit();await process_frame
	var patch=find_button(m.battle_controls,"supply_id","buffer")
	check(patch!=null and not patch.disabled,"actual battle damping patch enabled")
	var turn=m.state.g.battle.turn
	patch.pressed.emit();patch.pressed.emit();await process_frame
	check(m.state.g.supplies.buffer==0 and m.state.g.battle.turn==turn+1,"double input commits exactly one item/turn")
	var deadline=6.0
	while m.battle_animating and deadline>0:
		await create_timer(.1).timeout;deadline-=.1
	check(not m.battle_animating,"item animation ends")
	m.render_battle_controls("items");await process_frame
	check(find_button(m.battle_controls,"supply_id","buffer").disabled,"depleted battle item disabled")
	m.state.g.battle=null;m.clear(m.battle_layer);m.battle_layer=null;m.close_panel()
	m.state.visit("clearing");m.state.g.flags.deadAirAccepted=true;m.show_journal();await process_frame
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("Research: 0/2")),"quest tracker displays true progress")
	m.queue_free();await process_frame
	print("FIELD KIT UI FAILURES ",failures);quit(1 if failures else 0)
