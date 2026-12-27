extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case();await process_frame
	for action in ["field_left","field_right","field_up","field_down","field_confirm","field_cancel","field_terminal","field_partner","field_sprint","field_cases","field_map"]:
		ck(InputMap.has_action(action) and not InputMap.action_get_events(action).is_empty(),action+" centralized binding")
	var from=m.state.position();m.busy=true
	var ev=InputEventKey.new();ev.physical_keycode=KEY_D;ev.pressed=true;m._input(ev)
	ck(m.buffered_step==Vector2i.RIGHT,"rapid direction tap buffers while animation is active")
	m.busy=false;await create_timer(.35).timeout
	ck(m.state.position()==from+Vector2i.RIGHT and m.buffered_step==Vector2i.ZERO,"released tap commits once after prior motion")
	m.queue_free();await process_frame;quit(1 if fails else 0)
