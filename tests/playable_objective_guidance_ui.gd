extends SceneTree
var fail=0
func ck(v:bool,msg:String):
 if v:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();await process_frame
 var before=m.state.g.duplicate(true);ck(m.guide_button.visible and m.guide_button.text=="GUIDE","real optional guide button")
 m.guide_button.pressed.emit();await process_frame
 ck(m.guide_active and m.guide_button.text=="GUIDE ON" and not m.wayfinding.guide_steps.is_empty() and m.queue.is_empty() and m.state.g==before,"real guide presents walking path without moving or committing")
 m.show_local_map();await process_frame
 ck(m.layer.get_node("LocalFieldMap").survey.objectives.any(func(o):return o.id=="register"),"known objective in actual local survey")
 ck(m.layer.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("GOAL ") and b.text.contains("PERSONNEL")) or m.layer.find_children("*","Button",true,false).any(func(b):return b.text.begins_with("GOAL ")),"goal selectable through actual survey")
 m.close_panel();m.guide_button.pressed.emit();await process_frame;ck(m.wayfinding.guide_steps.is_empty() and not m.guide_active,"guide toggle clears path")
 m.state.g.flags.register=true;m.state.g.flags.orientation=true;m.state.visit("lab");m.state.g.x=2;m.state.g.y=6;m.load_map();await process_frame
 var bays=m.world.get_node("FloorDetails/CompatibilityArchitecture")
 for id in ["starter1","starter4","starter7"]:
  var bay=bays.get_node("Bay_"+id);var plate=bay.get_node("SpecimenStatus")
  ck(not bay.get_node("BayNumber").visible and plate.visible and plate.z_index==0 and m.world.get_node("FloorDetails").get_index()<m.world.get_node("Objects").get_index() and m.player.z_index==0,"visible nameplate paints behind recruit "+id)
 ck(m.world.get_node("Objects/PortalLabel_operations").text=="FIELD OPS","clear lab exit sign")
 ck(not m.state.field_objectives().any(func(x):return x.id=="operations"),"locked lab exit not promoted")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;quit(1 if fail else 0)
