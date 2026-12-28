extends SceneTree
const Policy=preload("res://scripts/MusicPolicy.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func cue(m,key:String):
	await create_timer(.55).timeout
	var exact=load("res://assets/music/"+key+".ogg")
	check(m.music_key==key and m.music.stream!=null and m.music.playing and m.music.stream.packet_sequence==exact.packet_sequence,"actual exact approved stream playing "+key)
	check(not m.spare_music.playing,"no competing stream after transition "+key)
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
	await cue(m,"title")
	m.start_case();await cue(m,"hq")
	m.state.visit("orientation");m.state.g.x=2;m.state.g.y=6;m.load_map();await cue(m,"hq")
	m.state.visit("lab");m.state.g.x=2;m.state.g.y=6;m.load_map();await cue(m,"starter")
	m.state.choose("AWE-004");m.refresh_music();await cue(m,"hq")
	m.state.visit("archive");m.state.g.x=8;m.state.g.y=3;m.load_map();await cue(m,"research")
	m.state.g.flags.deployed=true;m.state.g.flags.astralAccess=true;m.state.visit("astral");m.state.g.x=15;m.state.g.y=17;m.load_map();await cue(m,"astral")
	var current=m.music;var position=m.music.get_playback_position()
	m.show_journal();await process_frame;m.close_panel();await process_frame
	check(m.music==current and m.music_key=="astral" and m.music.get_playback_position()>=position,"minor menu preserves actual exploration stream")
	m.state.begin_battle("AWE-109","wild","Astral Plane",false);m.show_battle();await cue(m,"astral_wild")
	current=m.music;m.render_battle_controls("bind");await process_frame;m.render_battle_controls("items");await process_frame
	check(m.music==current and m.music_key=="astral_wild","binding and item menus preserve actual Astral combat track")
	await m.battle_use("retreat","")
	await cue(m,"astral")
	m.close_panel();m.handle({"kind":"dialogue","message":"Observation has occurred.","music_cue":"unobservable"})
	await cue(m,"unobservable");m.close_panel();await cue(m,"astral")
	m.handle({"kind":"dialogue","message":"Unassigned Geometry","music_cue":"intelligence"});await cue(m,"intelligence");m.close_panel();await cue(m,"astral")
	m.state.visit("road");m.state.g.x=2;m.state.g.y=6;m.load_map();await cue(m,"restricted")
	m.state.begin_battle("AWE-010","wild","Standard Environment",false);m.show_battle();await cue(m,"wild")
	# Deterministically calibrate HP in a disposable fixture, then use the
	# actual combat action and result presentation (do not manufacture win).
	m.state.g.battle.enemy.hp=1
	await m.battle_use("move","Tessellate")
	check(m.state.g.battle==null and m.layer!=null,"actual mechanical victory reached results")
	await cue(m,"victory")
	m.refresh_music();check(m.music_key=="victory","one-shot priority prevents generic regional override")
	await create_timer(5.0).timeout;await cue(m,"restricted")
	check(m.music_one_shot.is_empty(),"victory natural completion restores region")
	m.close_panel();m.state.recover();m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.show_battle();await cue(m,"wild")
	await m.battle_use("bind","Standard",0.0)
	check(m.state.g.battle==null and m.state.g.party.any(func(p):return p.id=="AWE-001"),"actual bound entity acquired")
	check(m.binding_audio.stream!=null and m.binding_audio.stream.resource_path=="res://assets/sfx/bind-accepted.wav","unassigned acquisition music uses its existing confirmed-acquisition SFX")
	await cue(m,"restricted");check(m.music_one_shot.is_empty(),"no victory track stacked over successful binding")
	m.close_panel();m.state.begin_battle("AWE-064","boss","Broadcast Interference",true);m.show_battle();await cue(m,"boss")
	# Isolated cue fixture only, not a claimed boss completion.
	m.state.g.battle=null;m.clear(m.battle_layer);m.battle_layer=null;m.close_panel();await cue(m,"restricted")
	var before=m.music_key;m.play_music("ancient");check(m.music_key==before,"missing unknown asset does not stop valid stream")
	m.set_music_volume(-16);m.set_master_volume(-5);check(abs(AudioServer.get_bus_volume_db(0)+5)<.1,"master gain controls actual audio bus");m.toggle_music();check(m.muted and m.music.volume_db<=-75,"actual mute and volume state update")
	var cfg=ConfigFile.new();check(cfg.load(m.AUDIO_SETTINGS)==OK and cfg.get_value("audio","music_db")==-16 and cfg.get_value("audio","master_db")==-5 and cfg.get_value("audio","muted"),"audio settings persisted")
	m.toggle_music();check(not m.muted and abs(m.music.volume_db+16)<.1,"unmute restores selected volume")
	m._notification(m.NOTIFICATION_APPLICATION_FOCUS_OUT);check(m.audio_suspended and m.music.stream_paused and (not m.spare_music.playing or m.spare_music.stream_paused),"suspension pauses active and any outgoing stream")
	m._notification(m.NOTIFICATION_APPLICATION_FOCUS_IN);check(not m.music.stream_paused and not m.spare_music.stream_paused,"focus resumes same streams")
	m.state.visit("lab");m.state.g.x=15;m.state.g.y=8;m.state.g.flags.training=true;m.load_map();m.handle(m.state.interact("rival"));await cue(m,"rival_theme")
	m.advance_page();m.advance_page();await cue(m,"agent")
	m.state.g.battle=null;m.clear(m.battle_layer);m.battle_layer=null;m.close_panel()
	m.state.visit("archive");m.state.g.x=16;m.state.g.y=7;m.load_map();m.handle(m.state.interact("story-quality-retention-box"));await cue(m,"revelation");m.close_panel();await cue(m,"research")
	m.state.visit("annex");m.state.g.x=2;m.state.g.y=6;m.load_map();await cue(m,"architecture")
	m.state.g.flags.astralAccess=true;m.state.visit("astral");m.state.g.x=15;m.state.g.y=17;m.load_map();await cue(m,"astral")
	await m.do_step(Vector2i.DOWN);await cue(m,"return");check(m.state.g.map=="expedition","return cue fires on actual committed expedition exit")
	await create_timer(9.1).timeout;await cue(m,"hq");check(m.music_one_shot.is_empty(),"return natural completion restores expedition hub cue")
	m.state.visit("operations");m.state.g.flags.resolved=true;m.state.g.x=14;m.state.g.y=7;m.load_map();m.handle(m.state.interact("certify"));await cue(m,"ending")
	m.advance_page();m.advance_page();m.advance_page();await cue(m,"hq")
	for player in m.find_children("*","AudioStreamPlayer",true,false):player.stop()
	await create_timer(.8).timeout;m.queue_free();await process_frame;print("MUSIC DIRECTOR FAILURES ",failures);quit(1 if failures else 0)
