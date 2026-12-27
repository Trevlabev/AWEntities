extends SceneTree
var failures=0
var checks=0
func check(ok:bool,msg:String):
	checks+=1
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case()
	check(m.has_method("configure_creature_pose"),"native visual pose pipeline exists")
	if not m.has_method("configure_creature_pose"):
		m.queue_free();await process_frame;quit(1);return
	var original=m.state.g.duplicate(true)
	for n in range(1,10):
		for side in ["front","back"]:
			var id="AWE-%03d"%n
			var key=id+"-"+side
			var view=TextureRect.new();view.texture=m.battle_actor_texture(key);m.screen.add_child(view)
			m.configure_creature_pose(view,id)
			check(view.material is ShaderMaterial,key+" has original anatomy motion profile")
			if view.material is ShaderMaterial:
				check(int(view.material.get_shader_parameter("family"))==floori(float(n-1)/3)+1,key+" has correct movement family")
				check(float(view.material.get_shader_parameter("appendage_start"))>0.0,key+" per-entity appendage pivot")
			view.queue_free()
	check(m.state.g==original,"pose configuration has no authority")
	m.state.choose("AWE-004");m.state.visit("lab");m.load_map();await process_frame
	for specimen in m.field_specimens:
		check(specimen.material is ShaderMaterial,"live lab specimen uses anatomy motion")
	check(m.partner.material is ShaderMaterial,"field partner uses anatomy motion")
	var before=m.state.g.duplicate(true)
	var material=m.partner.material
	var phase=material.get_shader_parameter("phase")
	await create_timer(.22).timeout
	check(m.partner.material.get_shader_parameter("phase")!=phase,"field creature phase advances")
	check(m.state.g==before,"field idle never changes game state")
	m.state.begin_battle("AWE-007","wild","Standard Environment",false);m.show_battle();await process_frame
	check(m.ally_view.material is ShaderMaterial and m.enemy_view.material is ShaderMaterial,"actual front/back battle views animated")
	check(m.ally_view.position.y>=m.battle_layer.get_node("enemy-telemetry").position.y+m.battle_layer.get_node("enemy-telemetry").size.y,"ally crest fully below opposing telemetry")
	before=m.state.g.duplicate(true)
	var pos=m.ally_view.position
	await m.actor_gesture(m.ally_view,"strike",1.0)
	check(m.ally_view.position.is_equal_approx(pos),"strike returns to exact authored battle position")
	check(m.state.g==before,"cosmetic action has no mechanical authority")
	check(float(m.ally_view.material.get_shader_parameter("drive"))==0.0,"gesture settles back to idle")
	await m.actor_gesture(m.enemy_view,"recoil",-1.0)
	check(m.state.g==before,"recoil is strictly cosmetic")
	check(m.enemy_view.material is ShaderMaterial,"recoil keeps entity anatomy")
	m.queue_free();await process_frame
	print("CREATURE MOTION CHECKS ",checks," FAILURES ",failures)
	quit(1 if failures else 0)
