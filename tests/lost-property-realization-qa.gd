extends SceneTree
const S=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,message:String):
 if ok:pass_count+=1;print("PASS ",message)
 else:fail_count+=1;push_error(message)
func _initialize():call_deferred("run")
func run():
 var source=OS.get_environment("AWE_DARK_FIXTURE")
 var s=S.new();ck(s.load_case(source),"actual earned Lost Property record loads")
 if s.g.map!="dark_lost_property":quit(1);return
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 var bag=app.world.get_node("Objects/Point_dark-lost-bag") as Sprite2D
 var anchor=bag.position
 ck(bag.texture.resource_path.ends_with("dark-june-satchel-tape.png"),"June's tape and impossible jacket shown in rich original bag")
 var p=bag.get_meta("point");var route=s.route(Vector2i(int(p.x),int(p.y)))
 for d in route.steps:ck(s.step(d.x,d.y),"actual walk to bag")
 var scene=s.interact(str(p.id))
 ck(scene.get("kind")=="liminalLost" and not s.g.liminalChapter.lost,"inspection alone cannot take June's tape")
 ck(scene.pages[0].get("illustration","")=="lost-property-satchel","authored first dialogue page reveals actual physical satchel")
 app.handle(scene);await process_frame
 ck(is_instance_valid(app.layer.get_node_or_null("LostPropertyCloseup")),"actual dialogue shows the bag close-up")
 app.close_panel()
 app.finish_liminal_event("lost");await process_frame
 ck(s.g.liminalChapter.lost,"actual conversation acknowledgement records June's choice")
 ck(is_instance_valid(app.layer) and app.layer.name=="LostPropertyChoiceReveal","committed choice visibly reveals the reclaimed-tape state")
 if is_instance_valid(app.layer):
  var after=app.layer.get_node_or_null("ReclaimedSatchel")
  ck(after!=null and after.texture.resource_path.ends_with("dark-june-satchel-reclaimed.png"),"post-choice close-up shows the exact after-state")
 await create_timer(1.45).timeout
 ck(not app.modal,"physical reveal returns control automatically")
 var before=JSON.stringify(s.g)
 app.refresh_field_objects();await process_frame
 ck(bag.texture.resource_path.ends_with("dark-june-satchel-reclaimed.png"),"only after June's choice does the tape disappear")
 ck(bag.position==anchor and JSON.stringify(s.g)==before,"bag projection preserves geometry and durable state")
 var follow=s.interact(str(p.id))
 ck(follow.get("artifact_visual","")=="lost-property-bag" and "tape is gone" in str(follow.message),"re-examination recognizes the visible change")
 ck(s.save_case("user://lost-property-after.json"),"save actual corrected bag record")
 var r=S.new();ck(r.load_case("user://lost-property-after.json") and r.g.liminalChapter.lost,"corrected record persists")
 app.state=r;app.start_case();await process_frame;await process_frame
 var restored=app.world.get_node("Objects/Point_dark-lost-bag") as Sprite2D
 ck(restored.texture.resource_path.ends_with("dark-june-satchel-reclaimed.png"),"reloading shows the physical consequence")
 app.queue_free();await process_frame
 print("LOST PROPERTY REALIZATION QA ",pass_count," checks / ",fail_count," failures");quit(1 if fail_count else 0)
