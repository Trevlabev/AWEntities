extends SceneTree
const S=preload("res://scripts/State.gd")
const Domain=preload("res://scripts/MemeticDomain.gd")
var checks=0;var fails=0
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:fails+=1;push_error(why)
func _initialize():call_deferred("run")
func run():
 var s=S.new();ck(s.load_case("user://152-workbench-woods.json"),"actual Listening Woods before comparison")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 var field=app.world.get_node_or_null("Objects/MemeticDomainField")
 ck(field!=null and field.resonant_cedars.size()==4,"four real tree anchors have paired original art")
 if field==null:quit(1);return
 for pair in field.resonant_cedars:
  ck(pair.closed.texture.resource_path.ends_with("resonant-cedar-closed.png") and pair.open.texture.resource_path.ends_with("resonant-cedar-open.png"),"real matching source textures")
  ck(pair.closed.position==pair.open.position and pair.closed.scale==pair.open.scale,"paired foot anchor and perspective stable")
  ck(pair.closed.visible and not pair.open.visible,"unsolved state preserves closed vocal cedar")
 var before=s.g.duplicate(true)
 app.show_alder_case(s.chapter2_offer("chapter2-voice-woods-test"));await process_frame
 var control=app.layer.get_node_or_null("MemeticWorkbench")
 if control==null:ck(false,"actual woods workbench available");quit(1);return
 control.order=[0,1,2]
 control.send_action();await process_frame;await process_frame
 ck(Domain.completed(s.g,Domain.spec_for_map("relay_woods")),"native comparison settles actual grove")
 field=app.world.get_node_or_null("Objects/MemeticDomainField")
 for pair in field.resonant_cedars:
  ck(not pair.closed.visible and pair.open.visible,"completed comparison opens cedar membranes")
 ck(before.party==s.g.party and before.credits==s.g.credits,"presentation does not mutate party or grant reward")
 s.save_case("user://153-cedar-open.json")
 var restored=S.new();ck(restored.load_case("user://153-cedar-open.json"),"native settled grove save reloads")
 app.state=restored;app.start_case();await process_frame
 field=app.world.get_node_or_null("Objects/MemeticDomainField")
 ck(field!=null and field.resonant_cedars.all(func(pair):return pair.open.visible and not pair.closed.visible),"permanent open cedar state derived from receipt on reload")
 print("RESONANT CEDARS ",checks," checks / ",fails," failures")
 quit(int(fails>0))
