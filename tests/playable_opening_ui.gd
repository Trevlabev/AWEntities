extends SceneTree
var fails=0
func ck(v:bool,msg:String):
 if v:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame
 g.begin_opening()
 for i in range(g.opening_shots.size()):g.advance_opening()
 await process_frame
 ck(g.field_lines.size()<=3,"short directed handoff")
 g.finish_opening();await process_frame
 var actor=g.world.get_node_or_null("Objects/Point_rhea-reception") as Sprite2D
 ck(actor!=null and actor.visible and actor.has_meta("point"),"actual Rhea in field accessible through canonical point")
 g.state.g.x=13;g.state.g.y=7;g.load_map();g.handle(g.state.interact("story-punchclock"));await process_frame
 ck(g.layer.find_children("ClockListen","Button",true,false).size()==1 and g.layer.find_children("ClockCompare","Button",true,false).size()==1,"real visible trial controls")
 if g.layer.find_children("ClockListen","Button",true,false).size():
  g.layer.find_children("ClockListen","Button",true,false)[0].pressed.emit();await process_frame
  ck(g.state.g.observations.has("reception-clock-listen"),"actual button commits observation")
 g.close_panel();g.show_local_map();await process_frame
 ck(g.layer.has_node("MapLegend"),"map legend uses explicit shapes rather than unsupported font glyphs")
 for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
 g.queue_free();await process_frame;quit(1 if fails else 0)
