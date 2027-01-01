extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func fixture(m,name:String)->bool:
 var folder=OS.get_environment("RETURN_FIXTURES")
 if folder.is_empty():folder="/tmp/awe-p4/data/godot/app_userdata/AWEntities- IRREGULAR"
 var s=State.new()
 if not s.load_case(folder+"/"+name+".json"):ck(false,"load actual "+name);return false
 m.state=s;m.start_case();await process_frame
 return true
func route(m,target:Vector2i):
 var p=m.state.route(target)
 if p.is_empty():ck(false,"actual route "+str(target));return
 for step in p.steps:
  await m.do_step(Vector2i(step));await process_frame
func pages(m):
 for i in range(12):
  if not m.modal:break
  if not m.page_queue.is_empty() or m.panel_done.is_valid():m.advance_page()
  else:m.close_panel()
  await process_frame
func part_press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func part_move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func part_drag(w,i:int):
 var p=w.point_for(i);part_press(w,p,true)
 var t=w.target_for(i) if w.has_method("target_for") else w.drag_target(i)
 part_move(w,t);part_press(w,t,false)
func part_tap(w,i:int):
 var p=w.point_for(i);part_press(w,p,true);part_press(w,p,false)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 if not await fixture(m,"return-archive-before"):quit(1);return
 m.reduced_scene_motion=true
 ck(m.world.get_node("Objects/Point_archive-origin").texture.resource_path.ends_with("astral-transcript-painterly.png"),"native authored physical return record")
 await capture("astral-archive-field")
 m.use_near();await process_frame
 ck(is_instance_valid(m.layer) and m.layer.name=="LiveRouteInstrument" and m.layer.get_node_or_null("PhysicalRoute")!=null,"actual archive control")
 await capture("astral-archive-choice");m.close_panel()
 if not await fixture(m,"return-gallery-before"):quit(1);return
 m.reduced_scene_motion=true
 var hinge=m.world.get_node("FloorDetails/ObservationBridge")
 ck(not hinge.get_meta("committed_walkable") and hinge.get_child_count()==5,"ghost span visibly uncommitted")
 ck(not m.state.valid_cell(Vector2i(16,12),m.state.map_data()),"UI cannot admit missing collision")
 ck(m.world.get_node("Objects/Point_gallery-near").texture.resource_path.ends_with("astral-observation-lens-painterly.png"),"native original rendered lens")
 ck(m.world.get_node("Objects/Point_gallery-far").texture.resource_path.ends_with("astral-observation-lens-painterly.png"),"native second angle")
 await capture("astral-gallery-before")
 m.use_near();await process_frame
 ck(is_instance_valid(m.layer) and m.layer.name=="LiveRouteInstrument" and m.layer.get_node_or_null("PhysicalRoute")!=null,"accessible real field interaction opens alignment")
 await capture("astral-gallery-choice")
 part_tap(m.layer.get_node("PhysicalRoute"),2);await process_frame
 ck(not m.state.valid_cell(Vector2i(16,12),m.state.map_data()),"incorrect input leaves gap")
 var align=m.layer.get_node("PhysicalRoute");part_drag(align,0);part_drag(align,1);part_tap(align,2);await create_timer(.12).timeout
 ck(m.state.valid_cell(Vector2i(16,12),m.state.map_data()),"actual control commits the relation")
 await pages(m)
 hinge=m.world.get_node("FloorDetails/ObservationBridge")
 ck(hinge.get_meta("committed_walkable") and hinge.get_children().filter(func(s):return s.has_meta("walkable")).all(func(s):return s.get_meta("walkable") and s.modulate.a==1.0),"reduced motion shows fully settled bridge")
 await capture("astral-gallery-aligned")
 await route(m,Vector2i(16,12))
 ck(m.state.position()==Vector2i(16,12) and m.player.position.distance_to(m.foot(Vector2i(16,12)))<.1,"real sprite physically walks across committed span")
 await capture("astral-gallery-crossing")
 ck(m.state.save_case("user://astral-ui-bridge.json"),"actual UI route save")
 var r=State.new();ck(r.load_case("user://astral-ui-bridge.json") and r.position()==Vector2i(16,12),"restored on real manifested geometry")
 await route(m,Vector2i(25,7));m.use_near();await process_frame;await capture("astral-gallery-echo");await pages(m)
 ck(m.state.g.observations.has("gallery-echo"),"actual June retained image learned")
 if not await fixture(m,"return-tribunal-guardian"):quit(1);return
 m.reduced_scene_motion=true
 var rig=m.world.get_node("Objects/Point_tribunal-guardian")
 ck(rig.visible and rig.get_script().resource_path.ends_with("PhantaxisRig.gd"),"articulated Phantaxis in actual authored arena")
 await capture("astral-tribunal-guardian")
 m.use_near();await process_frame
 var choice=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="FACE PHANTAXIS")
 ck(choice.size()==1,"actual confrontation choice")
 if choice.size()!=1:quit(1);return
 choice[0].pressed.emit();await process_frame
 await pages(m);await process_frame
 ck(m.state.g.battle!=null and m.state.g.battle.kind=="astral_guardian","committed battle through native menu")
 if m.state.g.battle==null:quit(1);return
 if not is_instance_valid(m.battle_layer):m.show_battle();await process_frame
 var intent=m.state.enemy_intent()
 ck(is_instance_valid(m.battle_layer.get_node_or_null("EnemyIntent")) and m.battle_layer.get_node("EnemyIntent").text.contains(str(intent.get("caption",""))) and not str(intent.get("caption","")).is_empty(),"actual guardian telegraph available")
 ck(is_instance_valid(m.battle_layer.get_node_or_null("FarReflection"))==(intent.get("kind")=="charge"),"reflected entity tell only appears during the actual charge")
 await capture("astral-tribunal-battle")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;print("ASTRAL EXPANDED UI CHECKS ",checks," FAILURES ",fails);quit(1 if fails else 0)
