extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	check(m.analog_direction(.2,.1)==Vector2i.ZERO,"analog dead zone")
	check(m.analog_direction(.9,.45)==Vector2i.RIGHT and m.analog_direction(-.8,.1)==Vector2i.LEFT,"dominant horizontal control")
	check(m.analog_direction(.4,-.9)==Vector2i.UP and m.analog_direction(-.1,.6)==Vector2i.DOWN,"dominant vertical control")
	m.start_case();await process_frame
	var initial=m.state.position();m.queue=[Vector2i.RIGHT,Vector2i.RIGHT,Vector2i.RIGHT];m.wanted_point={"id":"irrelevant"};m.held=Vector2i.LEFT
	await create_timer(.22).timeout
	m.held=Vector2i.ZERO;await process_frame
	check(m.queue.is_empty() and m.wanted_point.is_empty(),"manual control cancels queued destination and interaction")
	check(m.state.position().x<initial.x,"explicit player direction wins over click route")
	m.queue_free();await process_frame;print("RESONANCE CONTROL FAILURES ",failures);quit(1 if failures else 0)
