extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	for starter in ["AWE-001","AWE-004","AWE-007"]:
		var s=State.new();s.choose(starter);s.g.flags.deployed=true;s.visit("road");s.g.x=15;s.g.y=9
		var block=Vector2i(16,10);var p=s.traversal_details("service-cut")
		check(not s.valid_cell(block,s.map_data()),starter+" actual inherited barrier blocks path")
		check(p.can_activate and p.compatible.size()==1,starter+" each original family can help")
		check(s.interact("traversal-service-cut").kind=="traversal",starter+" actual field point uses existing traversal procedure")
		check(s.establish_traversal("service-cut","partner",0),starter+" actual partner commits passage")
		check(s.last_message.contains(str(s.data.entities[starter].name)),starter+" family-specific consequence")
		check(s.valid_cell(block,s.map_data()) and s.valid_cell(Vector2i(17,10),s.map_data()),starter+" passage actually changes movement authority")
		check(not s.establish_traversal("service-cut","partner",0),starter+" cannot duplicate resolution")
		var path="user://service-cut-"+starter+".json";s.save_case(path);var restore=State.new();check(restore.load_case(path) and restore.valid_cell(block,restore.map_data()),starter+" save and resume retains actual passage")
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame;game.start_case();game.state.choose("AWE-004");game.state.g.flags.deployed=true;game.state.visit("road");game.state.g.x=15;game.state.g.y=9;game.load_map();await process_frame
	game.partner_action();await process_frame
	check(game.modal,"Q near authored obstacle invokes actual traversal interface")
	var choices=[] if not is_instance_valid(game.layer) else game.layer.get_children().filter(func(n):return n is Button and n.text.begins_with("ASK"));check(choices.size()==1,"partner action provided")
	if choices.size()==1:choices[0].pressed.emit();await process_frame;await create_timer(.6).timeout
	check(game.state.g.traversal.has("service-cut") and not game.world.get_node("Objects/Obstacle_3").visible,"committed passage removes actual visible barrier")
	game.queue_free();await process_frame;quit(1 if failures else 0)
