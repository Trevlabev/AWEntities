extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case();m.state.choose("AWE-004");m.state.visit("road");m.state.begin_battle("AWE-013","wild","Mycelial Network",false);m.load_map();m.show_battle();await process_frame
	var direct=m.battle_controls.get_children().filter(func(n):return n is Button and n.has_meta("quick_move"))
	ck(direct.size()>=3,"ordinary attacks available directly on first battle surface")
	var ally=m.battle_layer.get_node("ally-telemetry");var enemy=m.battle_layer.get_node("enemy-telemetry")
	ck(ally.position.x<240 and enemy.position.x>240,"health telemetry is beside the correct creature")
	ck(m.ally_view.size.y>=100 and m.enemy_view.size.y>=100,"larger unobscured entities remain focal point")
	if direct.size()>0:
		var pp=m.state.g.party[0].pp.get(direct[0].get_meta("quick_move"),m.state.data.moves[direct[0].get_meta("quick_move")].pp);var move=direct[0].get_meta("quick_move");direct[0].pressed.emit();direct[0].pressed.emit();await process_frame
		ck(m.state.g.party[0].pp[move]==pp-1,"direct attack executes once through existing state authority")
		while m.battle_animating:await create_timer(.05).timeout
	m.state.g.battle=null;m.state.recover();m.state.set_difficulty("Operational");m.state.begin_battle("AWE-037","wild","Broadcast Interference",false);m.show_battle();await process_frame
	m.render_battle_controls("bind");await process_frame
	ck(m.battle_controls.has_node("BindingRequirements"),"binding clearly explains specific preparation")
	ck(m.battle_controls.has_node("BindingResearch"),"binding displays actual research and stability")
	ck(m.battle_controls.has_node("PrepareProtocol"),"switches directly to appropriate preparation without hidden actions")
	var ordinary=m.state.bind_details("Standard")
	ck(ordinary.can_attempt and ordinary.protocol=="Ordinary containment","ordinary encounters are not blocked by an obsolete research gate")
	m.state.g.battle.field_site="road:wild37";m.state.g.battle.field_rules=2
	ck(not m.state.bind_details("Standard").can_attempt and m.state.bind_details("Standard").protocol=="Suppression","actual authored Staticub exception retains suppression gate")
	m.state.g.battle=null;m.state.recover();m.state.begin_battle("AWE-001","wild","Standard Environment",false);m.show_battle();await process_frame
	# Binding remains exact one spend and creates genuine separate hardware/field visual.
	var n=m.state.g.anchors.Standard;m.battle_use("bind","Standard",.0);await create_timer(.42).timeout
	ck(m.battle_effects.has_node("BindingInstrument"),"physical instrument deploys in field rather than a generic thrown object")
	ck(m.state.g.anchors.Standard==n-1,"mechanical result spends one anchor only")
	while m.battle_animating:await create_timer(.05).timeout
	ck(m.layer.has_node("ConfirmedSpecimen"),"actual acquisition reaches genuine registration")
	m.queue_free();await process_frame;quit(1 if fails else 0)
