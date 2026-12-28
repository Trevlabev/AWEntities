extends SceneTree
var fails=0
func ck(v:bool,m:String):
 if v:print("PASS "+m)
 else:fails+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func run():
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.start_case()
 g.state.visit("lab");g.state.g.x=10;g.state.g.y=5;g.load_map()
 g.handle(g.state.interact("starter4"));await process_frame
 var b=g.layer.get_node_or_null("MeetStarter") as Button
 ck(b!=null,"actual first-contact control")
 if b:
  b.pressed.emit();await process_frame
  var gesture=g.layer.get_node_or_null("StarterGesture_trace") as Button
  ck(gesture!=null,"distinct Patterned gesture in actual UI")
  if gesture:
   gesture.pressed.emit();await process_frame
   ck(g.layer.name=="StarterExperiment" and not g.state.g.observations.has("starter-contact-AWE-004-trace"),"selecting gesture does not bypass interaction")
   for i in range(5):
    var node=g.layer.get_node_or_null("TrialNode_"+str(i)) as Button
    ck(node!=null,"actual spatial target "+str(i))
    if node:node.pressed.emit();await process_frame
   ck(g.state.g.observations.has("starter-contact-AWE-004-trace") and g.state.g.party.is_empty(),"actual gesture observes, does not bind")
   var back=g.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BACK TO PARTNER")[0]
   back.pressed.emit();await process_frame
   var bind=g.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BIND PARTNER")[0]
   bind.pressed.emit()
   while g.bond_animating:await create_timer(.1).timeout
   ck(g.state.g.party[0].id=="AWE-004","actual voluntary bond remains functional")
 for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
 g.queue_free();await process_frame;quit(1 if fails else 0)
