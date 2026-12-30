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
	var initial=m.state.position()
	# The current reception has an occupied staff tile immediately left of spawn.
	# Exercise real movement on an unoccupied, walkable tile instead.
	var direction=Vector2i.ZERO
	for candidate in [Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT]:
		var destination=initial+candidate
		if m.state.valid_cell(destination,m.state.map_data()) and m.state.point_at(destination).is_empty() and m.state.door_at(destination).is_empty():
			direction=candidate;break
	check(direction!=Vector2i.ZERO,"fixture offers an actual free adjacent tile")
	m.queue=[-direction,-direction,-direction];m.wanted_point={"id":"irrelevant"};m.held=direction
	for frame in range(60):
		await process_frame
		if m.state.position()!=initial:break
	m.held=Vector2i.ZERO;await process_frame
	check(m.queue.is_empty() and m.wanted_point.is_empty(),"manual control cancels queued destination and interaction")
	check(m.state.position()==initial+direction,"explicit player direction wins over click route")
	m.queue_free();await process_frame;print("RESONANCE CONTROL FAILURES ",failures);quit(1 if failures else 0)
