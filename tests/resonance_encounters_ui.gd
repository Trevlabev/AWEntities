extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.rival=true;m.state.g.flags.certification=true;m.state.g.rivalPartner="AWE-007"
	m.state.visit("lab");m.state.g.x=15;m.state.g.y=8;m.load_map();m.handle(m.state.interact("rival"));await process_frame
	var b=m.layer.get_children().filter(func(n):return n is Button and n.text=="BEGIN REMATCH");check(b.size()==1 and not b[0].disabled,"actual rival offers optional second evaluation")
	b[0].pressed.emit();await process_frame
	check(m.battle_layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("PARTNER 1/2")),"opposing party index visible")
	m.state.g.battle.enemy.hp=1;await m.battle_use("move","Strike");await process_frame
	check(m.state.g.battle!=null and m.state.g.battle.enemy.id=="AWE-037" and m.battle_layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("PARTNER 2/2")),"actual animated knockout rebuilds next opposing partner")
	m.state.g.battle.enemy.hp=1;await m.battle_use("move","Strike");await process_frame
	check(m.state.g.battle==null and m.state.flag("rivalRematch"),"actual final battle resolution")
	m.close_panel();m.state.begin_battle("AWE-064","boss","Broadcast Interference",true);m.state.g.battle.enemy.hp=25;m.show_battle();await process_frame
	await m.battle_use("move","Strike");await process_frame
	check(m.state.g.battle.phase==1,"former half health no longer skips the first form")
	m.state.g.battle.enemy.hp=1
	await m.battle_use("move","Strike");await process_frame
	check(m.state.g.battle.phase==2 and m.battle_layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("PHASE 2/2")),"boss transformation presents actual new phase")
	check(m.battle_layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("DEAD AIR")),"specific surge preview is visible")
	await m.battle_use("move","Disrupt");await process_frame
	check(not m.state.g.battle.charging,"actual interruption resolves correctly")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if failures else 0)
