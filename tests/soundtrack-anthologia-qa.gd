extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,message:String):
	checks+=1
	if ok:print("PASS ",message)
	else:failures+=1;push_error(message)
func run():
	var app=load("res://scenes/Main.tscn").instantiate()
	root.add_child(app);await process_frame
	app.start_case();await create_timer(.8).timeout
	var field_music=app.music
	var field_key=app.music_key
	app.show_soundtrack_player();await process_frame
	var player=app.soundtrack_menu
	ck(is_instance_valid(player),"actual native menu")
	ck(player.tracks.size()==app.available_music.size(),"all installed tracks available in All")
	ck(player.anthology.source_recording_count==172,"founder recording index")
	ck(player.anthology.views.function.size()==12 and player.anthology.views.album.size()==9 and player.anthology.views.playlist.size()==7,"all founder collections")
	for mode in ["function","album","playlist"]:
		player.set_mode(mode)
		var groups=player.anthology.views[mode]
		var counts={}
		for i in range(groups.size()):
			player.group_selector.select(i);player._select_group(i);await process_frame
			var expected=player.queue_indices(player.tracks,groups[i].keys)
			ck(player.active_indices==expected and player.rows.size()==expected.size(),mode+" / "+groups[i].name)
			for index in expected:counts[index]=int(counts.get(index,0))+1
		if mode!="playlist":ck(counts.size()==player.tracks.size() and counts.values().all(func(n):return n==1),mode+" complete unique")
	player.set_mode("album");player._select_group(0)
	player.select_track(player.active_indices[0]);await create_timer(.3).timeout
	var src=load("res://assets/music/"+player.tracks[player.selected].key+".ogg")
	ck(player.transport.playing and player.transport.stream.packet_sequence==src.packet_sequence and not player.transport.stream.loop,"actual game OGG unchanged")
	var preview=player.transport.stream
	var committed=player.playback_indices.duplicate()
	player.set_mode("playlist");player._select_group(0)
	ck(player.transport.stream==preview and player.playback_indices==committed,"browse without restarting current music or changing its committed queue")
	player.change_track(1);ck(player.selected==committed[1],"next remains in playing album while browsing playlist")
	player.select_track(player.active_indices[-1]);ck(player.playback_indices==player.active_indices,"explicit playback commits the new playlist");player._finished()
	ck(player.selected==player.active_indices[0],"playlist auto-advance in order")
	ck(app.music==field_music and field_music.stream_paused,"field director preserved while browsing")
	app.close_panel();await create_timer(.4).timeout
	ck(app.soundtrack_menu==null and app.music==field_music and app.music_key==field_key and not field_music.stream_paused,"field music restores on exit")
	for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
	preview=null;src=null
	app.queue_free();await create_timer(1.0).timeout
	print("NATIVE ANTHOLOGIA ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)
