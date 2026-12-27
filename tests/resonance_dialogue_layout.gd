extends SceneTree
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.begin_opening()
	for i in range(m.opening_shots.size()):m.advance_opening()
	await process_frame
	for i in range(m.field_lines.size()):
		m.field_text.visible_ratio=1.0
		await process_frame
		var n=m.field_text.get_line_count()
		var v=m.field_text.get_visible_line_count()
		check(v>=n,"scripted page "+str(i+1)+" includes every wrapped line ("+str(v)+"/"+str(n)+")")
		m.advance_opening()
		await process_frame
	check(m.running,"all expanded scripted dialogue pages hand off to real controls")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.6).timeout
	m.queue_free();await process_frame;quit(1 if failures else 0)
