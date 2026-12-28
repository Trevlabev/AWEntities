extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func press(m,text:String):
 var bs=m.battle_controls.find_children("*","Button",true,false).filter(func(b):return b.text.begins_with(text))
 ck(bs.size()==1 and not bs[0].disabled,"actual control "+text)
 if bs.size()==1 and not bs[0].disabled:bs[0].pressed.emit()
 await process_frame
func settle(m):
 for i in range(140):
  if not m.battle_animating:break
  await create_timer(.05).timeout
 await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=true;m.state.choose("AWE-004");m.state.visit("lab");m.state.g.x=10;m.state.g.y=8;m.load_map()
 var bays=m.world.get_node("FloorDetails/CompatibilityArchitecture")
 ck(bays.get_node("Zone_training").text=="VALE / PRACTICE" and bays.get_node("Zone_training").z_index==7,"actual training station plate")
 m.handle(m.state.interact("training"));await process_frame
 ck(m.battle_layer.get_node("CalibrationStage").text=="PRACTICE 0/3" and m.battle_controls.get_node("CalibrationComplete").disabled,"lesson hint and locked finish visible")
 for i in range(3):
  await press(m,"PROTOCOL")
  await press(m,["Observe","Reconcile","Guard"][i]);await settle(m)
  ck(m.battle_layer.get_node("CalibrationStage").text=="PRACTICE "+str(i+1)+"/3","actual procedure advances visible progress")
 ck(m.state.g.battle.enemy.hp==30 and not m.battle_controls.get_node("CalibrationComplete").disabled,"non-damage finish unlocked")
 await press(m,"FINISH LESSON");await settle(m)
 ck(m.state.flag("trainingCalibrated") and m.state.g.battle==null,"real finish commits once")
 ck(m.layer.find_children("*","Label",true,false).any(func(n):return n.text=="CALIBRATION COMPLETE"),"actual training-result title")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame;quit(1 if fails else 0)
