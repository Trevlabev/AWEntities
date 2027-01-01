extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();await process_frame
 var music=m.music
 var original=music.stream
 var v=VideoStreamPlayer.new();m.add_child(v);m.boss_video=v
 var timer=Timer.new();timer.wait_time=20;m.add_child(timer);timer.start();m.boss_reveal_timer=timer
 m.set_effects_volume(-8)
 m.play_binding_feedback("bind-accepted")
 m.play_action_effect("field-scan")
 ck(m.play_entity_voice("AWE-099","guard"),"actual authored vocal clip begins")
 var prior=m.state.g.duplicate(true)
 m._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);await process_frame
 ck(not m.audio_suspended and not music.stream_paused and not m.ambience.stream_paused,"default inactive window keeps score and ambience")
 ck(m.action_audio.stream!=null and m.binding_audio.stream!=null and m.entity_voice.stream!=null and not m.action_audio.stream_paused and not m.binding_audio.stream_paused and not m.entity_voice.stream_paused,"actual effects and authored voices continue")
 ck(not v.paused and not timer.paused,"boss film and reveal timer continue")
 ck(m.music==music and music.stream==original and m.state.g==prior,"focus loss preserves current score and game state")
 m._notification(NOTIFICATION_APPLICATION_FOCUS_IN);await process_frame
 if not m.has_method("set_pause_when_unfocused"):
  ck(false,"optional focus pause preference exposed");quit(1);return
 m.set_pause_when_unfocused(true)
 m._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);await process_frame
 ck(m.audio_suspended and music.stream_paused and m.ambience.stream_paused and v.paused and timer.paused,"opt-in suspends score, ambience and reveal")
 m._notification(NOTIFICATION_APPLICATION_FOCUS_IN);await process_frame
 ck(not music.stream_paused and not v.paused and not timer.paused,"opt-in resumes same media")
 m.scored_story_film=true;music.stream_paused=true
 m.set_pause_when_unfocused(false);m._notification(NOTIFICATION_APPLICATION_FOCUS_OUT);m._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
 ck(music.stream_paused,"focus cycling never unpauses intentionally paused scored-film music")
 m.scored_story_film=false
 var cfg=ConfigFile.new();ck(cfg.load(m.AUDIO_SETTINGS)==OK and cfg.get_value("audio","pause_when_unfocused",true)==false,"new preference saved")
 m.show_audio_settings();await process_frame
 var button=m.layer.get_node_or_null("BackgroundPlayback")
 ck(button is Button and button.text=="BACKGROUND: PLAY","visible native background setting defaults to PLAY")
 m.boss_video=null;m.boss_reveal_timer=null;m.queue_free();await process_frame
 print("BACKGROUND PLAYBACK ",checks-fails,"/",checks);quit(int(fails>0))
