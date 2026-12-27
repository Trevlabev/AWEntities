extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	m.start_case();m.show_menu();await process_frame
	ck(m.screen.theme.default_font.resource_path.contains("DMSans-Regular"),"central approved body type applied")
	var btn=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="DISPLAY")
	ck(btn.size()==1,"display preferences discoverable")
	if btn.size()==1:btn[0].pressed.emit();await process_frame
	var instant=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with("INSTANT"))
	instant[0].pressed.emit();await process_frame
	var reduced=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text.begins_with("SCENE MOTION"))
	reduced[0].pressed.emit();await process_frame
	ck(m.save_presentation_preferences() and m.text_speed=="Instant" and m.reduced_scene_motion,"actual controls persist settings")
	m.close_panel();m.show_pages([{"speaker":"VALE","role":"vale","text":"Observe before acting."},{"speaker":"VALE","role":"vale","text":"Second page."}],m.close_panel);await process_frame
	ck(m.dialogue_text.visible_ratio==1.0,"instant text is immediately visible")
	m.close_panel();m.text_speed="Slow";m.show_pages([{"speaker":"VALE","role":"vale","text":"This is a deliberately longer observation."},{"speaker":"VALE","role":"vale","text":"Second page."}],m.close_panel);await process_frame
	var before=m.page_queue.size();m.advance_conversation();await process_frame
	ck(m.dialogue_text.visible_ratio==1.0 and m.page_queue.size()==before,"first advance reveals text, not next page")
	m.advance_conversation();await process_frame;ck(m.page_queue.is_empty(),"second advance proceeds")
	m.close_panel();m.text_speed="Normal";m.reduced_scene_motion=false;m.save_presentation_preferences()
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	await create_timer(.6).timeout;m.queue_free();await process_frame;quit(1 if fails else 0)
