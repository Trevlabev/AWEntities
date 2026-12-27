extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
	else:print("PASS "+msg)
func _initialize():call_deferred("run")
func buttons_ok(container:Control, context:String):
	var buttons=container.get_children().filter(func(n):return n is Button)
	var valid=not buttons.is_empty()
	for i in range(buttons.size()):
		var r=buttons[i].get_rect()
		if not Rect2(Vector2.ZERO,Vector2(480,288)).encloses(r):
			valid=false;print(context," outside canvas: ",buttons[i].text," ",r)
		for j in range(i+1,buttons.size()):
			if r.intersects(buttons[j].get_rect()):
				valid=false;print(context," overlap: ",buttons[i].text," / ",buttons[j].text," ",r," ",buttons[j].get_rect())
	check(valid,context+" buttons non-overlap and within 480x288 logical canvas")
func image_box(container:Control,expected:Vector2,name:String):
	var art=container.get_children().filter(func(n):return n is TextureRect)[0]
	print(name," actual size ",art.size," source ",art.texture.get_size())
	check(art.size.is_equal_approx(expected),name+" texture uses intended bounded rect")
	return art
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;await process_frame
	var art=image_box(m.title_layer,Vector2(480,288),"title")
	check(art.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"title contains entire original composition")
	buttons_ok(m.title_layer,"title")
	var title_buttons=m.title_layer.get_children().filter(func(n):return n is Button)
	check(title_buttons.all(func(n):return n.size.is_equal_approx(Vector2(161,23))),"all title buttons share exact size")
	m.begin_opening();await process_frame;await process_frame
	image_box(m.opening_layer,Vector2(480,288),"cinematic")
	buttons_ok(m.opening_layer,"cinematic")
	for i in range(m.opening_shots.size()):m.advance_opening()
	await process_frame;await process_frame
	image_box(m.opening_layer,Vector2(107,95),"prologue high-detail portrait")
	buttons_ok(m.opening_layer,"prologue")
	check(m.field_text.size.x<=342.1,"prologue dialogue wraps within reserved width")
	m.finish_opening();await process_frame
	m.state.visit("orientation");m.load_map();m.show_pages([{"speaker":"INSTRUCTOR VALE","role":"vale","text":"Welcome to the Directorate. Please report unusual phenomena and remain clear of the stairways."}],m.close_panel);await process_frame;await process_frame
	image_box(m.layer,Vector2(125,125),"dialogue high-detail portrait")
	buttons_ok(m.layer,"dialogue")
	m.close_panel();m.show_menu();await process_frame;await process_frame
	buttons_ok(m.layer,"field terminal")
	m.close_panel();m.state.visit("lab");m.state.g.x=10;m.state.g.y=5;m.load_map()
	m.handle(m.state.interact("starter4"));await process_frame
	image_box(m.layer,Vector2(158,158),"starter portrait");buttons_ok(m.layer,"compatibility dossier")
	var bind=m.layer.get_children().filter(func(n):return n is Button and n.text=="BIND PARTNER")[0];bind.pressed.emit();await process_frame
	while m.bond_animating:await create_timer(.1).timeout
	m.state.g.x=10;m.state.g.y=8;m.load_map();m.handle(m.state.interact("training"));await process_frame;await process_frame
	image_box(m.battle_layer,Vector2(480,288),"battle background")
	check(m.enemy_view.size==Vector2(170,82) and m.ally_view.size==Vector2(178,76) and m.enemy_view.position.y+m.enemy_view.size.y<=124 and m.ally_view.position.y+m.ally_view.size.y<=172 and m.ally_view.position.y>=m.battle_layer.get_node("enemy-telemetry").position.y+m.battle_layer.get_node("enemy-telemetry").size.y,"battle sprites fit revised boxes without clipping the ally crest")
	buttons_ok(m.battle_controls,"battle command panel")
	m.render_battle_controls("techniques");await process_frame;await process_frame;buttons_ok(m.battle_controls,"technique selection")
	m.render_battle_controls("protocol");await process_frame;await process_frame;buttons_ok(m.battle_controls,"protocol procedures")
	m.render_battle_controls("dossier");await process_frame;await process_frame;buttons_ok(m.battle_controls,"battle dossier")
	m.state.g.battle=null;m.state.g.party.append(m.state.unit("AWE-007"));m.state.begin_battle("AWE-001","wild","Native QA",false);m.show_battle();await process_frame;await process_frame
	buttons_ok(m.battle_controls,"wild battle with switch, bind and withdrawal")
	m.render_battle_controls("bind");await process_frame;await process_frame;buttons_ok(m.battle_controls,"all anchor choices and bind confirmation")
	m.show_battle_switch();await process_frame;await process_frame
	buttons_ok(m.layer,"battle switch")
	m.state.g.battle=null;m.clear(m.battle_layer);m.battle_layer=null;m.close_panel();m.show_party();await process_frame;await process_frame
	buttons_ok(m.layer,"party")
	var icons=m.layer.find_children("*","TextureRect",true,false).filter(func(n):return n.texture!=null and n.texture.resource_path.ends_with("-icon.png"))
	for icon in icons:print("Party icon ",icon.size," texture ",icon.texture.get_size())
	check(icons.size()==2 and icons.all(func(n):return n.size.x<64 and n.size.y<64),"party icons remain compact")
	m.close_panel();m.show_journal();await process_frame;await process_frame
	buttons_ok(m.layer,"field dossier")
	m.queue_free();await process_frame;quit(1 if failures else 0)
