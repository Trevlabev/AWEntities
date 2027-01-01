extends SceneTree
var fails=0
func ck(v:bool,m:String):
 if v:print("PASS "+m)
 else:fails+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func physical(g,part:String):
 var w=g.layer.get_node_or_null("PhysicalStarterInstrument")
 ck(w!=null and w.ready_model and w.available.has(part),"actual spatial component "+part)
 if w==null:return
 var at=w.part_point(part)
 for down in [true,false]:
  var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=at;w._gui_input(e)
 await process_frame
func run():
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.start_case()
 g.state.visit("lab");g.state.g.x=10;g.state.g.y=5;g.load_map()
 g.handle(g.state.interact("starter4"));await process_frame
 var b=g.layer.get_node_or_null("MeetStarter") as Button
 ck(b!=null,"actual first-contact control")
 if b:
  b.pressed.emit();await process_frame
  var instrument=g.layer.get_node_or_null("PhysicalStarterInstrument")
  ck(instrument!=null and instrument.ready_model,"distinct physical Patterned spiral in actual UI")
  if instrument:
   await physical(g,"ST_Node0")
   ck(g.layer.name=="StarterExperiment" and not g.state.g.observations.has("starter-contact-AWE-004-trace"),"touching spiral to choose does not bypass interaction")
   for i in range(5):await physical(g,"ST_Node"+str(i))
   ck(g.state.g.observations.has("starter-contact-AWE-004-trace") and g.state.g.party.is_empty(),"actual gesture observes, does not bind")
   var back=g.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BACK TO PARTNER")[0]
   back.pressed.emit();await process_frame
   var bind=g.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BIND PARTNER")[0]
   bind.pressed.emit()
   while g.bond_animating:await create_timer(.1).timeout
   ck(g.state.g.party[0].id=="AWE-004","actual voluntary bond remains functional")
 for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
 g.queue_free();await process_frame;quit(1 if fails else 0)
