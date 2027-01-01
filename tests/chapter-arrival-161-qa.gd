extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var s=State.new()
 if not s.load_case("user://ordinary-hours-test.json"):push_error("earned ordinary closure missing");quit(1);return
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;app.reduced_scene_motion=false
 app.start_next_chapter("alder")
 if s.g.map!="alder_square" or s.g.alderBasin.phase!="investigating":push_error("native arrival incorrect");quit(1);return
 if DisplayServer.get_name()!="headless":
  await create_timer(.47).timeout
  if not is_instance_valid(app.screen.get_node_or_null("ChapterArrival")) or not app.field_transitioning:push_error("live map chapter card missing");quit(1);return
  await capture("alder-chapter-arrival")
  await create_timer(1.2).timeout
 if app.field_transitioning or not app.modal or not app.page_queue.any(func(p):return p.get("role")=="theo"):push_error("authored scene did not resume automatically");quit(1);return
 await capture("alder-opening-dialogue")
 print("NATIVE LIVE CHAPTER ARRIVAL PASS")
 app.queue_free();await process_frame;quit()
