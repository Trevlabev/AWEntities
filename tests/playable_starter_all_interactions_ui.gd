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
func run():
 for row in [
  ["AWE-001","starter1",5,"echo",["TrialEcho_1","TrialEcho_0","TrialEcho_1"]],
  ["AWE-001","starter1",5,"listen",[]],
  ["AWE-004","starter4",10,"trace",["TrialNode_0","TrialNode_1","TrialNode_2","TrialNode_3","TrialNode_4"]],
  ["AWE-004","starter4",10,"wait",[]],
  ["AWE-007","starter7",15,"reflect",["TrialAction_rotate_right","TrialAction_rotate_right","TrialAction_align"]],
  ["AWE-007","starter7",15,"angle",["TrialAction_step_right","TrialAction_step_right","TrialAction_inspect"]]]:
  var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.start_case()
  g.reduced_scene_motion=true
  g.state.visit("lab");g.state.g.x=row[2];g.state.g.y=5;g.load_map()
  g.handle(g.state.interact(row[1]));await process_frame
  await tap(g,"MeetStarter")
  await tap(g,"StarterGesture_"+row[3])
  ck(g.layer.name=="StarterExperiment" and g.layer.get_node("TrialGeometry").reduced and not g.state.g.research.has(row[0]),"reduced motion renders real experiment, no unearned observation")
  if row[4].is_empty():
   var limit=5.0
   while g.layer.name=="StarterExperiment" and limit>0:
    await create_timer(.1).timeout;limit-=.1
  else:
   for node in row[4]:await tap(g,node)
  ck(g.layer.name=="StarterContact" and g.state.g.observations.has("starter-contact-"+row[0]+"-"+row[3]) and g.state.g.party.is_empty() and g.layer.get_node_or_null("BindAfterContact") is Button,"gesture resolved into actual observation "+row[3])
  for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
  g.queue_free();await process_frame
 quit(1 if fails else 0)
