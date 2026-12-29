extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(parent,caption:String):
	var buttons=parent.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with(caption))
	check(buttons.size()==1 and not buttons[0].disabled,"actual enabled command "+caption)
	if buttons.size()==1 and not buttons[0].disabled:buttons[0].pressed.emit()
	await process_frame
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.g.x=9;m.state.g.y=4;m.state.g.dir="up";m.load_map()
	var opening=m.state.interact("wild13")
	check(opening.kind=="battle" and m.state.g.battle.enemy.id=="AWE-013","actual authored Colony encounter")
	m.show_battle();await process_frame
	await press(m.battle_controls,"PROTOCOL")
	await press(m.battle_controls,"Scan Field")
	var time_limit=6.0
	while m.battle_animating and time_limit>0:
		await create_timer(.1).timeout;time_limit-=.1
	check(not m.battle_animating and m.state.g.battle.scanned,"real Scan Field commits environmental research")
	await m.battle_use("bind","Material",0.0)
	check(m.layer.get_node_or_null("BoundSignature") is Label and m.layer.get_node("BoundSignature").text.contains("HYPHAL TOUCH"),"actual capture report exposes unique learned technique")
	await press(m.layer,"CONTINUE")
	m.show_party();await process_frame
	await press(m.layer,"SET LEAD")
	check(m.state.g.party[0].id=="AWE-013","actual roster chooses bound partner")
	m.show_partner_details(0,false);await process_frame
	check(m.layer.find_children("*","Label",true,false).any(func(n):return n.text.contains("Hyphal Touch") and n.text.contains("PP")),"owned signature present in actual profile")
	m.close_panel()
	m.state.g.party[0].hp=maxi(1,m.state.g.party[0].maxHp-7);check(m.state.interact("wild13").is_empty(),"contained individual no longer available");m.state.visit("clearing");m.state.g.x=15;m.state.g.y=8;m.load_map();m.state.interact("wild14");m.show_battle();await process_frame
	await press(m.battle_controls,"TECHNIQUES")
	var command=m.battle_controls.find_children("*","Button",true,false).filter(func(n):return n.get_meta("move_id","")=="Hyphal Touch")
	check(command.size()==1 and not command[0].disabled and command[0].text.contains("12/12"),"actual battle menu offers owned move and precise PP")
	var prior=int(m.state.g.battle.enemy.hp)
	if command.size()==1:command[0].pressed.emit()
	await create_timer(.30).timeout
	var fx=m.battle_effects.find_children("SignatureTechnique","",true,false)
	check(fx.size()==1 and fx[0].get_meta("technique")=="Hyphal Touch","actual committed move invokes its procedural animation")
	if command.size()==1:command[0].pressed.emit()
	time_limit=7.0
	while m.battle_animating and time_limit>0:
		await create_timer(.1).timeout;time_limit-=.1
	check(not m.battle_animating and int(m.state.g.party[0].pp.get("Hyphal Touch",0))==11,"double activation spends one PP and returns control")
	check(m.state.g.battle==null or int(m.state.g.battle.enemy.hp)<prior,"actual attack changed the enemy")
	# Reduced presentation uses a short static signature rather than moving
	# geometry, while keeping the same committed move authority.
	m.reduced_scene_motion=true
	if m.state.g.battle!=null:
		var q=m.begin_signature("Doorway Slip",Vector2(100,100),Vector2(350,75),Color.WHITE)
		check(q!=null and q.reduced and q.runtime<=.26,"reduced signature uses bounded still indication")
		if q!=null:await m.finish_signature(q)
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.8).timeout
	m.queue_free();await process_frame
	print("PARTNER SIGNATURE UI FAILURES ",failures);quit(1 if failures else 0)
