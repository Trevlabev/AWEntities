extends SceneTree
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func snap(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+name+".png")
func create_app(file:String):
 var s=load("res://scripts/State.gd").new()
 ck(s.load_case("user://"+file),"load real field journey "+file)
 var a=load("res://scenes/Main.tscn").instantiate()
 root.add_child(a);await process_frame
 a.reduced_scene_motion=true;a.state=s;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func run():
 var a=await create_app("195-echolet-second-before-observe.json")
 var p=a.state.habitat_point()
 ck(p.entity=="AWE-081" and a.state.nearby(p.id),"actual second habitat Echolet adjacent")
 ck(a.field_study_offer(p.id),"UI correctly offers a new local reading although already known")
 await snap("01-listening-woods-field")
 a.interact_world(p.id);await process_frame
 var btn=a.layer.get_node_or_null("FieldObserve")
 ck(btn!=null and not btn.disabled,"actual field-observe control available")
 await snap("02-echolet-observe")
 if btn!=null:btn.pressed.emit()
 await process_frame
 ck(a.state.g.ecology.regions.relay_woods.observed.has("AWE-081"),"visible observe commits native evidence")
 ck(a.layer.get_node_or_null("FieldObserve").disabled,"already observed control disabled")
 await snap("03-echolet-research")
 var r=load("res://scripts/State.gd").new()
 ck(r.load_case("user://native-case-v1.json") and r.g.ecology.regions.relay_woods.observed.has("AWE-081"),"actual UI saves evidence")
 a.show_archive_reader("AWE-081","study","recovered","","");await process_frame
 ck(a.state.dossier_record("AWE-081").study.field.regions.size()==2,"actual visible research has two places")
 await snap("04-archive-regional-log")
 var scroll=a.layer.find_child("SpecimenDocumentScroll",true,false)
 if scroll!=null:
  scroll.scroll_vertical=300;await process_frame;await snap("05-archive-locations")
 a.queue_free();await process_frame;await process_frame
 print("REGIONAL UI ",n," checks ",fail," failures");quit(1 if fail else 0)
