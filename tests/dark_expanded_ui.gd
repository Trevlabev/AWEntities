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
 if folder.is_empty():folder="/tmp/awe-p5/data/godot/app_userdata/AWEntities- IRREGULAR"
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
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 if not await fixture(m,"return-underpass-before"):quit(1);return
 m.reduced_scene_motion=true
 var field=m.world.get_node("FloorDetails/DarkFieldProjection")
 ck(not field.get_meta("committed_walkable") and field.get_child_count()==0,"unlit walkway not falsely rendered")
 ck(m.world.get_node("Objects/Point_underpass-lamp").texture.resource_path.ends_with("underpass-service-lamp.png"),"original physical service lamp")
 await capture("dark-underpass-before")
 m.use_near();await process_frame
 ck(is_instance_valid(m.layer) and m.layer.name=="DarkPuzzle","actual Return Switch controls")
 await capture("dark-underpass-choice")
 m.layer.get_node("DarkPuzzleChoice0").pressed.emit();await process_frame
 ck(not m.state.valid_cell(Vector2i(18,14),m.state.map_data()),"wrong action leaves real gap")
 m.layer.get_node("DarkPuzzleChoice1").pressed.emit();await create_timer(.12).timeout
 ck(m.state.valid_cell(Vector2i(18,14),m.state.map_data()),"correct switch manifests path")
 await pages(m)
 field=m.world.get_node("FloorDetails/DarkFieldProjection")
 ck(field.get_meta("committed_walkable") and field.get_children().filter(func(n):return n.has_meta("walkable")).size()==10,"all ten rendered grates correspond to committed cells")
 await capture("dark-underpass-lit")
 await route(m,Vector2i(18,14));ck(m.state.position()==Vector2i(18,14) and m.player.position.distance_to(m.foot(Vector2i(18,14)))<.1,"native sprite actually crosses light walkway")
 await capture("dark-underpass-crossing")
 ck(m.state.save_case("user://dark-ui-bridge.json"),"actual UI bridge save")
 var rest=State.new();ck(rest.load_case("user://dark-ui-bridge.json") and rest.position()==Vector2i(18,14),"reload physical bridge")
 if not await fixture(m,"return-signal-before"):quit(1);return
 m.reduced_scene_motion=true
 var lines=m.world.get_node("FloorDetails/DarkFieldProjection")
 ck(is_instance_valid(lines.get_node_or_null("AnnounceTest")) and is_instance_valid(lines.get_node_or_null("ExitTest")),"distinct visible world conductors")
 ck(m.world.get_node("Objects/Point_signal-exit-circuit").texture.resource_path.ends_with("signal-house-exit-breaker.png"),"physical independent breaker")
 await capture("dark-signal-field")
 m.use_near();await process_frame
 ck(is_instance_valid(m.layer) and m.layer.name=="DarkPuzzle","native patchboard interaction")
 await capture("dark-signal-both")
 m.layer.get_node("DarkPuzzleChoice0").pressed.emit();await process_frame
 ck(m.state.g.darkTopology.circuit.is_empty(),"unsafe test rejected")
 m.layer.get_node("DarkPuzzleChoice1").pressed.emit();await process_frame
 ck(m.layer.get_node("AnnounceIndicator").text.contains("ISOLATED") and m.layer.get_node("ExitIndicator").text.contains("LIT"),"real first test updates independent indicators")
 await capture("dark-signal-isolated")
 m.layer.get_node("DarkPuzzleChoice1").pressed.emit();await process_frame
 ck(State.DarkTopology.verified(m.state.g),"actual second test verifies exit")
 await pages(m);await capture("dark-signal-verified")
 if not await fixture(m,"return-platform-prepared"):quit(1);return
 m.reduced_scene_motion=true
 m.use_near();await process_frame
 var choice=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="ISOLATE ANNOUNCEMENT")
 ck(choice.size()==1,"prepared and battle offered only after June choice")
 if choice.size()!=1:quit(1);return
 choice[0].pressed.emit();await process_frame
 await capture("dark-platform-prepared")
 m.layer.get_node("DarkPuzzleChoice1").pressed.emit();await process_frame
 ck(not m.state.flag("darkFiled") and m.layer.get_node("AnnounceIndicator").text.contains("ISOLATED") and m.layer.get_node("ExitIndicator").text.contains("LIT"),"actual horn isolation without fake rescue")
 await capture("dark-platform-isolated")
 m.layer.get_node("DarkPuzzleChoice0").pressed.emit();await process_frame;await pages(m)
 ck(m.state.flag("darkFiled") and not m.state.flag("darkReunited"),"prepared route ends the announcement but not the rescue")
 var platform=m.world.get_node("FloorDetails/DarkFieldProjection")
 ck(is_instance_valid(platform.get_node_or_null("ActualExitLight")) and is_instance_valid(platform.get_node_or_null("HornState")),"real light remains while horn quiet")
 await capture("dark-platform-quiet")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;print("DARK EXPANDED UI CHECKS ",checks," FAILURES ",fails);quit(1 if fails else 0)
