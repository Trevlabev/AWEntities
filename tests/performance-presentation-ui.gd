extends SceneTree
var checks=0;var failures=0
func _initialize():call_deferred("run")
func ck(value:bool,why:String):
 checks+=1
 if value:print("PASS "+why)
 else:failures+=1;push_error("FAIL "+why)
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/qa136/"+name+".png")
func run():
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.show_title_settings();await process_frame
 var g=a.layer.get_node_or_null("GraphicsProfile") as Button
 ck(g!=null and g.visible and g.text.begins_with("GRAPHICS"),"title graphics setting is reachable")
 a.render_profile="Full";a.apply_render_profile()
 ck(root.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS,"Full mode retains display-resolution canvas")
 a.cycle_render_profile(true);await process_frame
 ck(a.render_profile=="Balanced" and root.content_scale_mode==Window.CONTENT_SCALE_MODE_VIEWPORT and root.content_scale_size==Vector2i(960,576),"balanced uses authored logical viewport")
 await capture("graphics-title")
 var cfg=ConfigFile.new()
 ck(cfg.load(a.PRESENTATION_SETTINGS)==OK and cfg.get_value("presentation","render_profile")=="Balanced","render choice persists independently of saves")
 a.load_presentation_preferences()
 ck(a.render_profile=="Balanced","render choice reloads")
 ck(a.state.load_case("user://legacy-late-case.json"),"restores genuine legacy field record")
 a.start_case();await process_frame;await process_frame
 var s=a.state
 var first=a.KinesisActors.recruit_frame(0,"down","idle",0)
 var next=a.KinesisActors.recruit_frame(0,"down","idle",1)
 ck(first!=null and next!=null and first!=next and first==a.KinesisActors.recruit_frame(0,"down","idle",0),"identical immutable actor frame reused rather than allocated per tick")
 ck(first.region!=next.region,"separate animation frames preserve independent crop geometry")
 var before=s.g.duplicate(true)
 a.show_presentation_settings();await process_frame
 ck(a.layer.get_node_or_null("GraphicsProfile")!=null,"graphics setting available from in-game terminal")
 await capture("graphics-in-game")
 a.render_profile="Automatic";a.set_controller_mode("Steam Deck",false)
 ck(root.content_scale_mode==Window.CONTENT_SCALE_MODE_VIEWPORT,"automatic selects balanced on Steam Deck controls")
 a.set_controller_mode("Standard",false)
 ck(root.content_scale_mode==Window.CONTENT_SCALE_MODE_CANVAS_ITEMS,"automatic retains full canvas on standard controllers")
 a.render_profile="Balanced";a.apply_render_profile();a.close_panel();await process_frame
 ck(s.g==before,"switching graphics does not change gameplay facts")
 var p=s.position();var d=Vector2i.ZERO
 for v in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
  if s.valid_cell(p+v,s.map_data()) and s.point_at(p+v).is_empty() and s.door_at(p+v).is_empty():d=v;break
 ck(d!=Vector2i.ZERO,"genuine restored map has a navigable step")
 if d!=Vector2i.ZERO:
  a.do_step(d);await create_timer(.5).timeout
  ck(s.position()==p+d and a.player.position.is_equal_approx(a.foot(p+d)),"balanced viewport preserves actual native movement and render coordinates")
 await capture("graphics-balanced-field")
 for n in a.find_children("*","AudioStreamPlayer",true,false):n.stop()
 a.queue_free();await process_frame
 print("PERFORMANCE PRESENTATION ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
