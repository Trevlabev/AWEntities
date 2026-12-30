extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
	if ok:checks+=1;print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func press(layer,caption:String)->bool:
	var bs=layer.find_children("*","Button",true,false).filter(func(b):return b.text==caption)
	if bs.size()!=1:return false
	bs[0].pressed.emit();return true
func _initialize():call_deferred("run")
func run():
	var m=load("res://scenes/Main.tscn").instantiate()
	root.add_child(m);await process_frame
	ck(is_instance_valid(m.title_layer) and m.state.conduit!=null and not m.state.conduit.enabled,"actual desktop title and disabled sharing")
	ck(press(m.title_layer,"SETTINGS"),"title settings reachable");await process_frame
	ck(press(m.layer,"KAPPALINK / LOCAL GAME SHARING"),"native link settings reachable");await process_frame
	ck(m.layer.name=="ConduitSettings" and is_instance_valid(m.layer.get_node_or_null("ConduitConsent")),"dedicated privacy/consent panel")
	ck(press(m.layer,"ENABLE LOCAL GAME SHARING"),"actual consent button");await process_frame
	ck(m.state.conduit.enabled and not FileAccess.file_exists(State.Conduit.SNAPSHOT_PATH),"title consent does not expose unstarted case")
	ck(press(m.layer,"RETURN"),"return to title settings");await process_frame
	ck(press(m.layer,"RETURN"),"return to title");await process_frame
	m.start_case();await process_frame
	ck(FileAccess.file_exists(State.Conduit.SNAPSHOT_PATH) and m.state.conduit.envelope.events.is_empty(),"real running case creates silent native feed")
	m.show_menu();await process_frame
	ck(press(m.layer,"DISPLAY"),"in-game display settings reachable");await process_frame
	ck(press(m.layer,"KAPPALINK / LOCAL GAME SHARING"),"native in-game sharing controls");await process_frame
	ck(press(m.layer,"DISCONNECT / STOP LOCAL SHARING"),"actual disconnect button");await process_frame
	ck(not FileAccess.file_exists(State.Conduit.SNAPSHOT_PATH) and not m.state.conduit.enabled,"actual disconnect removes feed")
	for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
	m.queue_free();await process_frame
	print("CONDUIT SETTINGS UI: ",checks," PASS / ",failures," FAIL")
	quit(1 if failures else 0)
