extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func settle(m):
 for i in range(160):
  if not m.battle_animating:break
  await create_timer(.05).timeout
 await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=true
 m.state.choose("AWE-004");m.state.visit("lab");m.state.g.x=10;m.state.g.y=8;m.load_map()
 var vale=m.state.map_data().points.filter(func(p):return p.id=="training")[0]
 ck(vale.asset=="map-vale" and vale.label=="INSTRUCTOR VALE","field station metadata identifies the actual instructor")
 var sprite=m.world.get_node("Objects/Point_training") as Sprite2D
 var actor_texture=sprite.texture
 var correct_actor=actor_texture.resource_path.ends_with("map-vale.png") or (actor_texture is AtlasTexture and actor_texture.atlas.resource_path=="res://assets/actor_motion/vale-idle.png" and str(sprite.get_meta("ActorMotionKey","")).begins_with("vale/"))
 ck(correct_actor,"rendered station uses actual Vale static art or authored Vale animation atlas, not the Personnel officer")
 m.handle(m.state.interact("training"));await process_frame
 for i in range(3):
  var next=["Observe","Reconcile","Guard"][i]
  var control=m.battle_controls.get_node_or_null("Lesson_"+next)
  ck(control!=null and not control.disabled,"direct, immediately visible lesson action "+next)
  if control==null:break
  control.pressed.emit();await settle(m)
  ck(m.state.training_details().stage==i+1,"actual canonical lesson stage "+str(i+1))
 if m.state.training_details().get("ready",false):
  var finish=m.battle_controls.get_node_or_null("CalibrationComplete");ck(finish!=null and not finish.disabled,"finish lesson accessible on command deck")
  if finish!=null:finish.pressed.emit();await settle(m)
  ck(m.state.flag("trainingCalibrated") and m.state.g.battle==null,"training complete without damage")
  m.load_map();await process_frame
  ck(m.world.get_node("FloorDetails/CompatibilityArchitecture/Zone_training").text=="VALE / CLEARED","physical station acknowledges successful practice")
 for p in m.find_children("*","AudioStreamPlayer",true,false):p.stop()
 m.queue_free();await process_frame;quit(1 if fails else 0)
