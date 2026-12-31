extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
	checks+=1
	if ok:print("PASS ",msg)
	else:failures+=1;push_error(msg)
func run():
	var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
	app.start_case();await create_timer(.8).timeout
	var director=app.music
	var key:String=app.music_key
	var original:float=director.get_playback_position()
	app.show_menu();await process_frame
	var launch=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="SOUNDTRACK")
	ck(launch.size()==1,"soundtrack launcher visible in field terminal")
	app.show_soundtrack_player();await process_frame
	var player=app.soundtrack_menu
	ck(is_instance_valid(player),"actual native soundtrack interface opens")
	ck(player.tracks.size()==app.available_music.size(),"all available manifest recordings present once: "+str(player.tracks.size()))
	ck(director.stream_paused and app.music==director,"gameplay director paused without replacement")
	player.select_track(0);await create_timer(.35).timeout
	var source=load("res://assets/music/"+player.tracks[0].key+".ogg")
	ck(player.transport.playing and player.transport.stream.packet_sequence==source.packet_sequence,"plays actual existing OGG packet sequence")
	ck(not player.transport.stream.loop,"preview is finite, independent of gameplay loop")
	ck(player.transport.get_playback_position()>0,"real playback progresses")
	player.toggle_playback();ck(player.user_paused and player.transport.stream_paused,"pause preserves selected stream")
	app._notification(app.NOTIFICATION_APPLICATION_FOCUS_OUT);app._notification(app.NOTIFICATION_APPLICATION_FOCUS_IN)
	ck(player.transport.stream_paused and director.stream_paused,"focus return preserves intentional pause and gameplay suspension")
	player.toggle_playback();ck(not player.transport.stream_paused,"play resumes recording")
	player.change_track(1);ck(player.selected==1,"next selects recording")
	player.change_track(-1);ck(player.selected==0,"previous selects recording")
	player._seek(10.0);await create_timer(.25).timeout
	ck(player.transport.get_playback_position()>=9.0,"seek moves actual recording")
	app.close_panel();await create_timer(.35).timeout
	ck(app.soundtrack_menu==null and not is_instance_valid(player),"leaving field player releases transport")
	ck(app.music==director and app.music_key==key and not director.stream_paused and director.get_playback_position()>=original,"gameplay resumes original stream and position")
	app.show_soundtrack_player();await process_frame
	app.soundtrack_menu.select_track(2)
	app.show_menu();await process_frame
	ck(app.soundtrack_menu==null and app.music==director and not director.stream_paused,"back to terminal restores original gameplay immediately")
	for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
	app.queue_free();await process_frame
	print("SOUNDTRACK ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)
