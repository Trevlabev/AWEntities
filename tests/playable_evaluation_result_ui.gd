extends SceneTree
var fail=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=true;m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.visit("lab");m.state.g.x=15;m.state.g.y=8;m.load_map()
 m.handle(m.state.interact("rival"));await process_frame
 ck(m.state.g.battle!=null and m.state.g.battle.kind=="rival","actual supervised rival encounter")
 m.state.g.battle.enemy.hp=1
 var result=m.state.action("move","Strike")
 ck(result.get("won",false) and result.get("evaluation_completed",false) and m.state.g.rheaEvaluation=="won","victory records evaluation with existing outcome")
 m.finish_battle(result,"AWE-007","rival");await process_frame
 ck(m.layer.find_children("*","Label",true,false).any(func(n):return n.text=="EVALUATION COMPLETE"),"actual result describes supervised exercise")
 ck(not m.layer.find_children("*","Label",true,false).any(func(n):return n.text=="INCIDENT RESOLVED"),"friendly match is not an incident")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame;quit(1 if fail else 0)
