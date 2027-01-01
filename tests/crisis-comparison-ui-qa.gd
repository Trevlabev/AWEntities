extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://episode-zero-qualified-AWE-004.json"),"earned fixture loaded")
 if fails>0:quit(1);return
 app.reduced_scene_motion=true;app.start_case();await process_frame
 var event=app.state.interference_postcredits("user://162-ui.json")
 ck(event.get("id")=="INT-10","native incident occurs")
 app.begin_interference(event,false);await process_frame
 ck(app.state.interference_acknowledge("INT-10","user://162-ui.json"),"original witness acknowledged")
 app.interference_active_id="";app.close_panel()
 app.load_map();await process_frame
 app.show_crisis_comparison(app.close_panel);await process_frame
 var t=app.layer.get_node_or_null("LiveArchiveInstrument")
 ck(t!=null and t.photos.size()==3 and t.ready_model,"comparison workbench reached")
 if t==null:quit(1);return
 ck(t.photos[0].resource_path.contains("astral") and t.photos[1].resource_path.contains("damp") and t.photos[2].resource_path.contains("broken"),"actual three original rendered material states")
 var before=app.state.g.duplicate(true)
 ck(not t.can_file() and not app.layer.has_node("AttestCrisisComparison"),"unplaced evidence cannot be filed")
 await drag(t,t.part_point("AR_Record"),t.part_point("AR_Record"))
 ck(app.state.g==before,"premature physical record rejected")
 await capture("crisis-comparison-initial")
 await drag(t,t.part_point("AR_Card0"),t.drop_point(0))
 await drag(t,t.part_point("AR_Card1"),t.drop_point(1))
 await drag(t,t.part_point("AR_Card2"),t.drop_point(2))
 ck(t.can_file(),"real pointer drag places three records")
 ck(app.state.g==before,"draft does not alter save")
 await drag(t,t.part_point("AR_Record"),t.part_point("AR_Record"));await process_frame
 ck(app.state.g==before and is_instance_valid(t),"wrong material comparisons do not commit")
 await drag(t,t.part_point("AR_Card2"),t.drop_point(0))
 await drag(t,t.part_point("AR_Card0"),t.drop_point(1))
 await drag(t,t.part_point("AR_Card1"),t.drop_point(2))
 ck(t.assigned==[2,0,1],"all three placements can be corrected")
 await capture("crisis-comparison-attestation")
 await drag(t,t.part_point("AR_Record"),t.part_point("AR_Record"));await process_frame
 ck(app.state.g.observations.has("crisis-independent-banks"),"actual attestation files native finding")
 ck(app.layer.get_node_or_null("LiveArchiveInstrument")==null,"new character response follows successful filing")
 await capture("crisis-comparison-vale-response")
 print("CRISIS COMPARISON UI ",checks-fails,"/",checks);quit(int(fails>0))
