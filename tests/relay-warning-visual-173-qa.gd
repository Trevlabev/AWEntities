extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(sec:float):await create_timer(sec).timeout
func snap(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func drag(tool:Control,a:Vector2,b:Vector2):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=a;e.pressed=true;tool._gui_input(e);await process_frame
 var m=InputEventMouseMotion.new();m.position=b;m.button_mask=MOUSE_BUTTON_MASK_LEFT;tool._gui_input(m);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=b;e.pressed=false;tool._gui_input(e);await process_frame
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3)
 var s=main.state
 ck(s.load_case("user://188-warning-return-before.json"),"earned return and acknowledged witness")
 # The player stands where the native return placed them. Step once to the
 # actual residue's interaction range rather than injecting a case flag.
 var origin=s.position()
 var reached=false
 for d in [Vector2i(1,0),Vector2i(0,1)]:
  if s.step(d.x,d.y):reached=true;break
 ck(reached and s.position()!=origin,"normal local step to receiver")
 main.start_case();await pause(.6)
 ck(main.field_context_action().point.get("id","")=="interference:INT-13","actual adjacent action advertises manifested receiver")
 main.use_near();await pause(.3)
 ck(is_instance_valid(main.layer) and main.layer.name=="RelayWarningComparison","actual field interaction opens read-only receiver")
 if not is_instance_valid(main.layer) or main.layer.name!="RelayWarningComparison":quit(1);return
 var tool=main.layer.get_node_or_null("LiveArchiveInstrument")
 ck(tool!=null and tool.ready_model and not tool.can_file(),"fresh physical read head cannot file")
 if tool==null:quit(1);return
 await snap("01-warning-parked")
 await drag(tool,tool.part_point("AR_Head"),tool.drop_point(0));await pause(.2)
 ck(not tool.can_file() and tool.seen==[0],"source read leaves local gate closed")
 await snap("02-original-source")
 await drag(tool,tool.part_point("AR_Head"),tool.drop_point(1));await pause(.2)
 ck(tool.can_file() and tool.seen==[0,1],"local reading enables physical attestation")
 await snap("03-local-warning")
 await drag(tool,tool.part_point("AR_Record"),tool.part_point("AR_Record"));await pause(.55)
 ck(s.g.observations.has("relay-independent-warning"),"real physical record commits native archive")
 if is_instance_valid(main.cast_intro_layer):main.finish_cast_intro();await pause(.35)
 await snap("04-vale-response")
 main.show_institutional_record("relay-independent-warning",main.close_panel);await pause(.3)
 ck(main.layer.name=="InstitutionalRecord","native archive renders retained document")
 await snap("05-archive")
 quit(int(fails>0))
