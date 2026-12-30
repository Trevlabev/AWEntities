extends SceneTree
const S=preload("res://scripts/State.gd")
var passes=0
var fails=0
func ck(ok:bool,message:String):
 if ok:passes+=1;print("PASS ",message)
 else:fails+=1;push_error(message)
func _initialize():call_deferred("run")
func fixture(name:String)->String:
 return OS.get_environment("AWE_ASTRAL_FIXTURES").path_join(name+".json")
func verify_fixture(name:String,expected:Array):
 var s=S.new()
 ck(s.load_case(fixture(name)),"actual earned "+name+" record loads")
 if s.g.map=="reception":return
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 var snap=JSON.stringify(s.g)
 app.refresh_field_objects();await process_frame
 var objects=app.world.get_node("Objects")
 var original=load("res://scenes/Map_"+str(s.g.map)+".tscn").instantiate()
 for row in expected:
  var n=objects.get_node_or_null("Point_"+row[0]) as Sprite2D
  ck(is_instance_valid(n),name+" retains "+str(row[0])+" point")
  if n==null:continue
  ck(n.texture!=null and n.texture.resource_path.ends_with(row[1]+".png"),name+" "+str(row[0])+" uses purpose-built rendered instrument")
  ck(n.has_meta("AstralInstrumentPhase") and int(n.get_meta("AstralInstrumentPhase"))==int(row[2]),name+" "+str(row[0])+" projects actual canonical phase")
  ck(n.texture_filter==CanvasItem.TEXTURE_FILTER_LINEAR,name+" painted artwork smooth")
  var old=original.get_node_or_null("Objects/Point_"+row[0]) as Sprite2D
  ck(old!=null and n.position==old.position,name+" original interaction anchor preserved")
  ck(n.visible==s.point_available(str(row[0])),name+" original admission preserved")
 var old_dressing=original.get_node_or_null("FloorDetails/ArtDirection")
 var new_dressing=app.world.get_node_or_null("FloorDetails/ArtDirection")
 if old_dressing and new_dressing:
  for item in old_dressing.get_children():
   if not item is Sprite2D or item.texture==null or not item.texture.resource_path.ends_with("astral-marker.svg"):continue
   var rendered=new_dressing.get_node_or_null(str(item.name)) as Sprite2D
   ck(rendered!=null and rendered.texture.resource_path.ends_with("astral-facet-cluster.png"),name+" active schematic way-mark replaced with coherent original stone")
   ck(rendered!=null and rendered.position==item.position,name+" original decorative geometry preserved")
 original.free()
 ck(JSON.stringify(s.g)==snap,name+" projection did not mutate durable state")
 app.queue_free();await process_frame
func verify_activation():
 var s=S.new()
 ck(s.load_case(fixture("return-rupture")),"actual arrival fixture for beacon activation")
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 var west=app.world.get_node("Objects/Point_astral-approach-west") as Sprite2D
 var east=app.world.get_node("Objects/Point_astral-approach-east") as Sprite2D
 ck(int(west.get_meta("AstralInstrumentPhase",-1))==0 and int(east.get_meta("AstralInstrumentPhase",-1))==0,"both unobserved beacons remain dormant")
 var p=west.get_meta("point")
 var route=s.route(Vector2i(int(p.x),int(p.y)))
 ck(not route.is_empty(),"actual walkable route to western beacon")
 for move in route.steps:ck(s.step(move.x,move.y),"ordinary step toward beacon")
 var old=JSON.stringify(s.g)
 var result=s.interact(str(p.id))
 ck(s.flag("astralLampWest") and not s.flag("astralLampEast"),"actual contact lights precisely one beacon")
 ck(old!=JSON.stringify(s.g),"real contact changed the canonical state")
 app.refresh_field_objects()
 ck(int(west.get_meta("AstralInstrumentPhase",-1))==1 and int(east.get_meta("AstralInstrumentPhase",-1))==0,"committed beacon phase alone changes")
 await create_timer(.8).timeout
 ck(absf(float(west.material.get_shader_parameter("phase"))-1.0)<.01,"activation tween completes at actual lit state")
 app.reduced_scene_motion=true;app.refresh_field_objects();await process_frame
 ck(float(west.material.get_shader_parameter("motion"))==0.0 and float(west.material.get_shader_parameter("phase"))==1.0,"reduced motion keeps physical activation without pulse")
 ck(s.save_case("user://field103-beacon-activated.json"),"actual beacon progression survives durable save")
 var restored=S.new()
 ck(restored.load_case("user://field103-beacon-activated.json") and restored.flag("astralLampWest") and not restored.flag("astralLampEast"),"first beacon reloads without fabricating second")
 app.queue_free();await process_frame
func verify_heart_reveal():
 var s=S.new()
 ck(s.load_case(fixture("return-heart-before")),"actual pre-Heart record for reveal")
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame;await process_frame
 var heart=app.world.get_node("Objects/Point_astral-heart") as Sprite2D
 var anchor=heart.position
 ck(heart.texture.resource_path.ends_with("astral-heart-painterly.png"),"unfiled Heart uses intact original geometry")
 ck(s.complete_astral("listen").ok and s.g.returnSpine.artifact=="recovered","actual Heart resolution earns the Return Switch")
 app.refresh_field_objects();await process_frame
 ck(heart.texture.resource_path.ends_with("astral-heart-open-painterly.png"),"resolved Heart physically opens")
 ck(heart.position==anchor,"Heart interaction anchor stays unchanged")
 ck(is_instance_valid(heart.get_node_or_null("HeartResolving")),"visible Heart transition begins once")
 await create_timer(1.0).timeout
 ck(not is_instance_valid(heart.get_node_or_null("HeartResolving")),"transition cleans up")
 app.refresh_field_objects();await process_frame
 ck(not is_instance_valid(heart.get_node_or_null("HeartResolving")),"repeat field refresh does not replay animation")
 ck(int(heart.get_meta("AstralInstrumentPhase",-1))==2,"settled open scene reflects canonical filing")
 app.queue_free();await process_frame
func run():
 await verify_fixture("return-rupture",[["astral-approach-west","astral-beacon-painterly",0],["astral-approach-east","astral-beacon-painterly",0]])
 await verify_fixture("return-before-fold",[["astral-fold-console","astral-relation-console-painterly",0],["astral-west","astral-observation-plinth-painterly",0],["astral-east","astral-resonance-plinth-painterly",0]])
 await verify_fixture("return-after-fold",[["astral-fold-console","astral-relation-console-painterly",1],["astral-witness-lens","astral-observation-lens-painterly",0]])
 await verify_fixture("return-archive-before",[["archive-correlator","astral-relation-console-painterly",0],["archive-origin","astral-transcript-painterly",1],["archive-substituted","astral-transcript-painterly",1]])
 await verify_fixture("return-gallery-before",[["gallery-near","astral-observation-lens-painterly",1],["gallery-far","astral-observation-lens-painterly",1],["gallery-alignment","astral-relation-console-painterly",0]])
 await verify_fixture("return-gallery-bridge",[["gallery-alignment","astral-relation-console-painterly",1]])
 await verify_fixture("return-tribunal-guardian",[["tribunal-choice","astral-resonance-plinth-painterly",1]])
 await verify_fixture("return-heart-before",[["astral-heart","astral-heart-painterly",1]])
 await verify_fixture("return-heart-exit",[["astral-heart","astral-heart-open-painterly",2]])
 await verify_activation()
 await verify_heart_reveal()
 print("ASTRAL INSTRUMENT QA ",passes," checks / ",fails," failures");quit(1 if fails else 0)
