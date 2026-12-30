extends SceneTree
const State=preload("res://scripts/State.gd")
const I=preload("res://scripts/Interference.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(good:bool,msg:String):
 checks+=1
 if good:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func capture(app,name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await process_frame
 root.get_texture().get_image().save_png("/tmp/awe-interference-"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true
 ck(app.state.load_case("user://fabula-optional-complete.json"),"genuine legacy completed case")
 app.start_case();await process_frame
 var e=I.by_id("INT-02")
 var route=app.state.route(I.center(e))
 ck(not route.is_empty(),"actual operations route")
 for d in route.steps:
  await app.do_step(d)
  if app.modal:break
 ck(app.state.g.interference.pending==[e.id],"native actual movement triggered once")
 ck(app.layer.name=="BureauSpeakerDialogue" or app.layer.name=="Dialogue","witness dialogue displayed")
 ck(app.world.get_node_or_null("Objects/Interference_relief_INT-02")!=null,"physical relief exists")
 ck(app.world.get_node_or_null("FloorDetails/Interference_floor_INT-02")!=null,"floor residue exists")
 await capture(app,"operations-dialogue")
 while app.modal and app.state.g.interference.pending.has(e.id):
  app.advance_page();await process_frame
 ck(app.state.g.interference.pending.is_empty(),"dialogue acknowledgement saves")
 await capture(app,"operations-settled")
 app.start_case();await process_frame
 ck(app.world.get_node_or_null("Objects/Interference_relief_INT-02")!=null and not app.modal,"settled residue recovers without replay")
 app.show_journal("observations");await process_frame
 ck(app.layer.find_child("INT-02",true,false)!=null,"case file includes witness")
 app.close_panel()
 # Earned fixture data with a native positional move to the entrance.
 app.state.new_case()
 app.start_case();await process_frame
 ck(app.world.has_node("VitalityField"),"reception vitality layer")
 ck(app.world.get_node_or_null("Objects/Obstacle_1/Vitality_monitor")!=null,"monitor anchored to actual terminal")
 app.reduced_scene_motion=false
 var vita=app.world.get_node("VitalityField")
 vita.set_reduced(false)
 var m=app.world.get_node("Objects/Obstacle_1/Vitality_monitor")
 await create_timer(.30).timeout
 ck(m.frame>0,"monitor atlas advancing")
 await capture(app,"reception")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("INTERFERENCE / VITALITY UI ",checks," checks / ",failures," failed")
 quit(1 if failures else 0)
