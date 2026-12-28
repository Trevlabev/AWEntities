extends SceneTree
var fail=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("hall");m.state.g.x=6;m.state.g.y=3;m.state.g.dir="up";m.load_map();await process_frame
 ck(m.action_button.visible and m.action_button.text.contains("ROOM 04"),"facing door not radio behind it")
 m.action_button.pressed.emit()
 await create_timer(1.4).timeout
 ck(m.state.g.map=="guest04" and not m.state.g.evidence.has("broadcast"),"touch door actually transitions without unrelated clue")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;quit(1 if fail else 0)
