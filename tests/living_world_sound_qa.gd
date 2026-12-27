extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.start_case();g.state.choose("AWE-004");g.state.g.flags.deployed=true;g.state.visit("road");g.state.g.x=9;g.state.g.y=4;g.load_map();await process_frame
	var weather=g.world.get_node_or_null("OutdoorWeather");ck(weather!=null and not weather.reduced,"actual outdoor wind and water layer")
	ck(g.ambience_key=="ambient-pines" and g.ambience.stream is AudioStreamWAV and g.ambience.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"actual forestry ambience loops independently of soundtrack")
	var old=g.state.g.duplicate(true);var w=float(weather.elapsed);await create_timer(.12).timeout;ck(weather.elapsed>w and g.state.g==old,"environmental movement never changes game facts")
	g.play_action_effect("technique-patterned");ck(g.action_audio.stream!=null and g.action_audio.stream.resource_path.ends_with("technique-patterned.wav"),"distinct nonmusical action cue loaded")
	g.state.visit("motel");g.state.g.x=2;g.state.g.y=6;g.load_map();ck(g.ambience_key=="ambient-motel","interior sound replaces rather than stacks ambience")
	g.state.begin_battle("AWE-001","wild","QA",false);g.show_battle();await process_frame;ck(g.ambience_key=="" and not g.ambience.playing,"battle does not accumulate a regional audio source")
	g.state.g.battle=null;g.state.g.flags.astralAccess=true;g.state.visit("astral");g.state.g.x=15;g.state.g.y=17;g.load_map();await process_frame
	var arch=g.world.get_node_or_null("AstralArchitecture");ck(is_instance_valid(arch) and arch.get_child_count()==6,"original floating architecture integrated in actual Astral scene")
	for n in arch.get_children():var q:Vector2i=n.get_meta("void_cell");ck(not g.state.map_data().walk[q.y*int(g.state.map_data().width)+q.x],"floating object exists only in nonwalkable void")
	g.state.g.flags.astralWest=true;g.refresh_hud();ck(arch.west,"actual observed plinth changes presentation")
	g.queue_free();await process_frame;quit(1 if fails else 0)
