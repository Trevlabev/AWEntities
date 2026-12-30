extends SceneTree
var failures=0
func ck(ok:bool,what:String):
 if ok:print("PASS ",what)
 else:failures+=1;push_error(what)
func _initialize():call_deferred("run")
func run():
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.start_case()
 g.state.visit("lab");g.state.g.x=10;g.state.g.y=5;g.load_map()
 g.handle(g.state.interact("starter4"));await process_frame
 var meet=g.layer.get_node_or_null("MeetStarter") as Button
 var bind=g.layer.get_node_or_null("DirectBindStarter") as Button
 ck(meet!=null and meet.get_meta("preferred_focus",false),"first-contact route receives primary focus before meeting")
 ck(bind!=null and bind.text=="BIND WITHOUT MEETING","immediate binding is explicitly voluntary, not mistaken for first contact")
 ck(g.state.g.party.is_empty(),"opening candidate panel commits nothing")
 for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
 g.queue_free();await process_frame;quit(1 if failures else 0)
