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
	examine(m.state,A);examine(m.state,B);examine(m.state,C)
	var result=examine(m.state,TERMINAL);m.load_map();m.handle(result);await process_frame
	var open=m.layer.find_child("OpenCorrelation",true,false)
	check(open is Button,"actual environmental inspection exposes evidence board")
	if open is Button:
		open.pressed.emit();await process_frame
		check(m.layer.name=="CorrelationBoard","board shows in game")
		for item in [["instrument",A],["signal",B],["record",C]]:
			var card=m.layer.find_child("Evidence_"+item[1],true,false)
			check(card is Button and not card.disabled,"discovered evidence is selectable")
			if card is Button:card.pressed.emit();await process_frame
			var slot=m.layer.find_child("Claim_"+item[0],true,false)
			check(slot is Button and not slot.disabled,"actual claim action")
			if slot is Button:slot.pressed.emit();await process_frame
		var submit=m.layer.find_child("FileCorrelation",true,false)
		check(submit is Button and not submit.disabled,"filing accessible after all associations")
		if submit is Button:submit.pressed.emit();await process_frame
		check(m.state.correlation_status().filed,"actual panel commits solved investigation")
	m.queue_free();await process_frame
	print("CORRELATION CHECKS ",checks," FAILURES ",failures)
	quit(0 if failures==0 else 1)
