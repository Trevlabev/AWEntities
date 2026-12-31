extends SceneTree
func _initialize():call_deferred("run")
func snap(name:String):
 await process_frame;await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 var p=OS.get_environment("AWE_CANDIDATE_CAPTURE").path_join(name)
 print("CAPTURE ",p," ",im.get_size());assert(im.save_png(p)==OK)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 assert(m.state.load_case("user://vox-field-AWE-099.json"))
 m.start_case();await create_timer(.3).timeout
 var press=InputEventKey.new();press.keycode=KEY_RIGHT;press.physical_keycode=KEY_RIGHT;press.pressed=true;Input.parse_input_event(press)
 await create_timer(1.5).timeout
 press=InputEventKey.new();press.keycode=KEY_RIGHT;press.physical_keycode=KEY_RIGHT;press.pressed=false;Input.parse_input_event(press)
 await create_timer(.2).timeout;await snap("ridge-shoreline-actual.png")
 m.queue_free();await process_frame;await process_frame
 m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004");m.state.g.flags.training=true;m.state.g.flags.rival=true;m.state.g.rheaEvaluation="won";m.state.visit("lab")
 var pt=m.state.map_data().points.filter(func(p):return p.id=="rival")[0]
 for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  var q=Vector2i(pt.x,pt.y)+d
  if m.state.valid_cell(q,m.state.map_data()) and m.state.point_at(q).is_empty() and m.state.door_at(q).is_empty():m.state.g.x=q.x;m.state.g.y=q.y;break
 m.load_map();m.handle(m.state.interact("rival"));await process_frame
 for i in range(9):
  if not is_instance_valid(m.layer):push_error("Rhea UI not open");quit(1);return
  if m.layer.get_node_or_null("WardPersonnelPhotograph")!=null:
   await create_timer(.3).timeout;await snap("rhea-ward-actual.png");break
  if m.layer.name=="RheaPersonalChoice":break
  m.advance_page();await process_frame
 quit(0)
