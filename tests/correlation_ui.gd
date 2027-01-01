extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
var checks=0
const TERMINAL="story-quality-retention-box"
const A="story-quality-flooded-equipment"
const B="story-quality-carrier-memo"
const C="story-drawer"
func check(ok:bool,msg:String):
	checks+=1
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func examine(s,id:String)->Dictionary:
	var spec=s.data.environmentStories[id]
	s.visit(spec.map)
	for v in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var p=Vector2i(spec.x,spec.y)+v
		if s.valid_cell(p,s.map_data()) and s.point_at(p).is_empty() and s.door_at(p).is_empty():
			s.g.x=p.x;s.g.y=p.y;return s.interact(id)
	return {}
func drag(n:Control,a:Vector2,b:Vector2):
	var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=n.get_global_transform_with_canvas()*a;root.push_input(e,true);await process_frame
	var v=InputEventMouseMotion.new();v.button_mask=MOUSE_BUTTON_MASK_LEFT;v.position=n.get_global_transform_with_canvas()*b;root.push_input(v,true);await process_frame
	e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=n.get_global_transform_with_canvas()*b;root.push_input(e,true);await process_frame
func run():
	var s=State.new()
	var opened=examine(s,TERMINAL)
	check(opened.get("correlation",false),"retention observation exposes investigation")
	if not s.has_method("correlation_status"):
		check(false,"field correlation authority missing")
		quit(1);return
	check(s.correlation_status().found==0,"unobserved records concealed")
	check(not s.link_correlation("instrument",A),"undiscovered evidence cannot be attached")
	examine(s,A);examine(s,B);examine(s,C)
	check(s.correlation_status().found==3,"three legitimate physical observations recovered")
	check(not s.link_correlation("instrument",A),"cannot file away from archive")
	examine(s,TERMINAL)
	check(s.link_correlation("instrument",B),"can build tentative hypothesis")
	check(s.link_correlation("signal",A),"can connect another observed record")
	check(s.link_correlation("record",C),"claim can cite archive record")
	var before=s.g.credits
	check(not s.file_correlation(),"incorrect associations cannot resolve")
	check(s.g.credits==before,"incorrect filing has no reward")
	check(s.link_correlation("instrument",A),"replace association")
	check(s.link_correlation("signal",B),"reassign previous record")
	check(s.save_case("user://correlation-qa.json"),"tentative evidence board saved")
	var r=State.new()
	check(r.load_case("user://correlation-qa.json"),"case restored")
	check(r.correlation_status().links==s.correlation_status().links,"precise evidence assignments persist")
	check(r.file_correlation(),"correct proof closes investigation")
	check(r.g.credits==before+30,"exact reward once")
	check(not r.file_correlation() and r.g.credits==before+30,"repeat filing does not duplicate")
	check(r.g.evidence.is_empty() and not r.flag("roomAccess"),"main quest unaffected")
	check(r.save_case("user://correlation-qa.json"),"completed case saves")
	var rr=State.new()
	check(rr.load_case("user://correlation-qa.json") and rr.correlation_status().filed,"completed case restores")
	# Real panel path, same authority and actual UI controls.
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case()
	# Actual board initially has no recovered cards.
	var initial_open=examine(m.state,TERMINAL);m.load_map();m.handle(initial_open);await process_frame
	var entry=m.layer.find_child("OpenCorrelation",true,false)
	if entry is Button:entry.pressed.emit();await process_frame
	var empty=m.layer.get_node_or_null("LiveCorrelationBoard")
	check(empty!=null and empty.ready_model and empty.recovered==[false,false,false] and not empty.can_file(),"missing source cards physically unavailable")
	if empty!=null:check(not empty.nodes.AR_Card0.visible and not empty.nodes.AR_Card1.visible and not empty.nodes.AR_Card2.visible,"unrecovered geometry hidden")
	m.close_panel()
	examine(m.state,A);examine(m.state,B);examine(m.state,C)
	var result=examine(m.state,TERMINAL);m.load_map();m.handle(result);await process_frame
	var open=m.layer.find_child("OpenCorrelation",true,false)
	check(open is Button,"actual environmental inspection exposes evidence board")
	if open is Button:
		open.pressed.emit();await process_frame
		check(m.layer.name=="CorrelationBoard","board shows in game")
		var tool=m.layer.get_node_or_null("LiveCorrelationBoard")
		check(tool!=null and tool.ready_model and tool.recovered==[true,true,true],"actual recovered evidence in physical board")
		if tool==null:quit(1);return
		var initial=m.state.g.duplicate(true);var credit=m.state.g.credits
		check(m.state.save_case("user://189-correlation-before.json"),"actual recovered board checkpoint")
		await drag(tool,tool.part_point("AR_Record"),tool.part_point("AR_Record"))
		check(m.state.g==initial,"empty physical board cannot file")
		for item in [[0,0],[1,1],[2,2]]:
			await drag(tool,tool.part_point("AR_Card"+str(item[0])),tool.drop_point(item[1]))
		check(tool.can_file() and m.state.correlation_status().links.size()==3,"all speculative physical links persisted")
		check(m.state.save_case("user://189-correlation-wrong.json"),"browser wrong-board checkpoint")
		await drag(tool,tool.part_point("AR_Record"),tool.part_point("AR_Record"))
		await create_timer(.5).timeout
		check(not m.state.correlation_status().filed and m.state.g.credits==credit and not tool.locked,"wrong physical file rejected without reward")
		# Clear by actual contact then build the correct associations.
		await drag(tool,tool.part_point("AR_Reset"),tool.part_point("AR_Reset"))
		check(m.state.correlation_status().links.is_empty() and tool.assigned==[-1,-1,-1],"physical reset clears only temporary links")
		for item in [[1,0],[2,1],[0,2]]:
			await drag(tool,tool.part_point("AR_Card"+str(item[0])),tool.drop_point(item[1]))
			check(m.state.correlation_status().links.size()>0,"actual physical association saved")
		check(tool.can_file() and tool.assigned==[1,2,0],"correct actual evidence association")
		await drag(tool,tool.part_point("AR_Record"),tool.part_point("AR_Record"))
		await create_timer(.5).timeout
		check(m.state.correlation_status().filed and m.state.g.credits==credit+30,"actual physical record commits solved investigation once")
	m.queue_free();await process_frame
	print("CORRELATION CHECKS ",checks," FAILURES ",failures)
	quit(0 if failures==0 else 1)
