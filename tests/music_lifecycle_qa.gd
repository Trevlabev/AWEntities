extends SceneTree
# Actual committed double manifestation through visible controls. Levels are
# explicit fixture calibration, not a claim about Episode Zero progression.
var failures=0
var capture:AudioEffectCapture
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(m,caption:String):
	var buttons=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text==caption)
	check(buttons.size()==1 and not buttons[0].disabled,"enabled "+caption)
	if buttons.size()==1 and not buttons[0].disabled:buttons[0].pressed.emit()
	await process_frame
func position(m):
	return m.music.get_playback_position()
func signal_rms()->float:
	var frames=capture.get_buffer(capture.get_frames_available())
	if frames.is_empty():return 0.0
	var energy=0.0
	for v in frames:energy+=v.length_squared()
	return sqrt(energy/(frames.size()*2.0))
func actual_track(m,key:String)->bool:
	var source=load("res://assets/music/"+key+".ogg")
	return m.music_key==key and m.music.playing and m.music.stream is AudioStreamOggVorbis and m.music.stream.packet_sequence==source.packet_sequence
func run():
	capture=AudioEffectCapture.new();capture.buffer_length=.5
	AudioServer.add_bus_effect(0,capture)
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	await create_timer(.5).timeout
	check(actual_track(m,"title"),"title uses exact approved Ogg packet sequence")
	m.start_case();check(m.state.choose("AWE-004"),"fixture starter selected")
	m.state.g.party[0].merge(m.state.unit("AWE-004",14),true)
	m.refresh_music();await create_timer(.7).timeout
	check(actual_track(m,"hq"),"HQ exact regional cue")
	var hq_pos=position(m)
	m.show_journal();await process_frame;m.close_panel();await create_timer(.15).timeout
	check(actual_track(m,"hq") and position(m)>=hq_pos,"ordinary menu preserves current regional position")
	var paused_player=m.music;var prior_pause_position=position(m)
	m.set_pause_when_unfocused(true)
	m._notification(m.NOTIFICATION_APPLICATION_FOCUS_OUT);m.refresh_music()
	check(m.music==paused_player and m.music.stream_paused,"same regional request does not replace focus-paused player")
	m._notification(m.NOTIFICATION_APPLICATION_FOCUS_IN);await create_timer(.15).timeout
	check(m.music==paused_player and position(m)>=prior_pause_position,"same region resumes position after focus")
	m.show_partner_details(0,false);await process_frame
	await press(m,"MANIFEST LATTIX");await press(m,"MANIFEST")
	await create_timer(1.2).timeout
	check(m.state.g.party[0].id=="AWE-005" and actual_track(m,"manifestation"),"first committed transformation starts exact soundtrack")
	var first_pos=position(m)
	check(first_pos>.75,"first soundtrack progresses before skip: "+str(first_pos))
	capture.clear_buffer();await create_timer(.16).timeout
	var rms1=signal_rms()
	check(rms1>0.0001,"actual audio mix nonzero during first reveal: "+str(rms1))
	await press(m,"SKIP REVEAL");await press(m,"PROFILE")
	await press(m,"MANIFEST AUREHEDRON");await press(m,"MANIFEST")
	await create_timer(.25).timeout
	var second_pos=position(m)
	check(m.state.g.party[0].id=="AWE-006" and actual_track(m,"manifestation"),"second committed transformation selects exact soundtrack")
	check(second_pos>=0.0 and second_pos<.60 and second_pos<first_pos,"second independent reveal restarts one-shot at opening: "+str(second_pos))
	await create_timer(.25).timeout
	check(not m.spare_music.playing,"no overlapping duplicate manifestation stream")
	capture.clear_buffer();await create_timer(.2).timeout
	var rms2=signal_rms()
	check(rms2>0.0001,"actual audio mix nonzero after restart: "+str(rms2))
	await press(m,"SKIP REVEAL");await press(m,"PROFILE");m.close_panel()
	# Let actual short cue end naturally; no fake finished callback.
	await create_timer(7.0).timeout
	check(actual_track(m,"hq") and m.music_one_shot.is_empty() and not m.spare_music.playing,"natural manifestation end restores single HQ stream")
	check(position(m)>=hq_pos,"HQ resumes prior position after event")
	var prior=m.music
	m.play_one_shot("acquire")
	check(m.music==prior and actual_track(m,"hq"),"unassigned acquisition track cannot interrupt valid music")
	# Repeated playback must respect selected volume, mute and focus state.
	m.set_music_volume(-16);m.toggle_music();m.play_one_shot("manifestation")
	await create_timer(.6).timeout
	m._notification(m.NOTIFICATION_APPLICATION_FOCUS_OUT)
	m.play_one_shot("manifestation")
	print("PAUSE WITNESS ",m.music_key," playing=",m.music.playing," paused=",m.music.stream_paused," gain=",m.music.volume_db," spare=",m.spare_music.playing)
	var expected=load("res://assets/music/manifestation.ogg")
	check(m.music_key=="manifestation" and m.music.stream.packet_sequence==expected.packet_sequence and m.music.stream_paused and m.music.volume_db<=-75 and not m.spare_music.playing,"restarted cue remains muted and paused without overlap")
	m._notification(m.NOTIFICATION_APPLICATION_FOCUS_IN);m.toggle_music()
	await create_timer(.3).timeout
	check(actual_track(m,"manifestation") and not m.music.stream_paused and abs(m.music.volume_db+16)<.1,"resume and unmute respect the selected gain")
	# Fault injection: a stopped player does not emit the natural finished
	# signal. The next regional refresh must recover rather than latch silence.
	m.music.stop();m.refresh_music();await create_timer(.6).timeout
	check(actual_track(m,"hq") and m.music_one_shot.is_empty(),"unexpected stopped one-shot recovers to regional music")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1);capture=null
	await create_timer(.8).timeout;m.queue_free();await process_frame
	print("MUSIC LIFECYCLE FAILURES ",failures)
	quit(1 if failures else 0)
