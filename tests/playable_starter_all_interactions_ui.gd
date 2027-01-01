extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func tap(g,node:String):
 var b=g.layer.get_node_or_null(node) as Button
 ck(b!=null and not b.disabled,"actual control "+node)
 if b and not b.disabled:b.pressed.emit()
 await process_frame
func physical(g,part:String):
 var w=g.layer.get_node_or_null("PhysicalStarterInstrument")
 ck(w!=null and w.ready_model and w.available.has(part),"actual modeled component "+part)
 if w==null:return
 var at=w.part_point(part)
 for down in [true,false]:
  var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=at;w._gui_input(e)
 await process_frame
func key(g,action:String):
 var w=g.layer.get_node_or_null("PhysicalStarterInstrument")
 if w==null:return
 var e=InputEventAction.new();e.action=action;e.pressed=true;w._gui_input(e)
 await process_frame
func run():
 for row in [
  ["AWE-001","starter1",5,"echo","ST_PadR",["ST_PadR","ST_PadL","ST_PadR"]],
  ["AWE-001","starter1",5,"listen","ST_Quiet",[]],
  ["AWE-004","starter4",10,"trace","ST_Node0",["ST_Node0","ST_Node1","ST_Node2","ST_Node3","ST_Node4"]],
  ["AWE-004","starter4",10,"wait","ST_Quiet",[]],
  ["AWE-007","starter7",15,"reflect","ST_Reflect",[]],
  ["AWE-007","starter7",15,"angle","ST_Carriage",[]]]:
  var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.start_case()
  g.reduced_scene_motion=true
  g.state.visit("lab");g.state.g.x=row[2];g.state.g.y=5;g.load_map()
  g.handle(g.state.interact(row[1]));await process_frame
  await tap(g,"MeetStarter")
  await physical(g,row[4])
  var instrument=g.layer.get_node_or_null("PhysicalStarterInstrument")
  ck(g.layer.name=="StarterExperiment" and instrument!=null and instrument.reduced and instrument.ready_model and not g.state.g.research.has(row[0]),"reduced motion renders real experiment, no unearned observation")
  if instrument==null:g.queue_free();await process_frame;continue
  if row[3] in ["reflect","angle"]:
   instrument.selected=0
   await key(g,"ui_accept");await key(g,"ui_right");await key(g,"ui_right");await key(g,"ui_accept")
   await physical(g,"ST_Record")
  elif row[5].is_empty():
   var limit=5.0
   while g.layer.name=="StarterExperiment" and limit>0:
    await create_timer(.1).timeout;limit-=.1
  else:
   for part in row[5]:await physical(g,part)
  ck(g.layer.name=="StarterContact" and g.state.g.observations.has("starter-contact-"+row[0]+"-"+row[3]) and g.state.g.party.is_empty() and g.layer.get_node_or_null("BindAfterContact") is Button,"gesture resolved into actual observation "+row[3])
  for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
  g.queue_free();await process_frame
 quit(1 if fails else 0)
