extends SceneTree
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func snap(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+name+".png")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func create_app(s):
 var a=load("res://scenes/Main.tscn").instantiate()
 root.add_child(a);await process_frame
 a.reduced_scene_motion=false;a.state=s;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func run():
 for id in ["approach","woods"]:
  var s=load("res://scripts/State.gd").new()
  ck(s.load_case("user://195-"+id+"-before.json"),"earned "+id+" entry")
  var row=s.DeadAirChapter.Domain.spec_for_map(str(s.g.map))
  var raw_map=s.data.maps[str(s.g.map)].duplicate(true)
  for i in [0,1]:
   ck(go(s,row.points[i]),"physically walk to "+row.points[i])
   ck(s.chapter2_action(row.points[i],"memetic_read","user://195-visual-test.json").get("ok",false),"read actual case evidence")
  ck(go(s,row.points[2]),"physically walk to comparison object")
  var a=await create_app(s)
  var domain=a.world.get_node("Objects/MemeticDomainField")
  ck(domain.ground_material!=null and domain.ground_material.get_shader_parameter("settled")==0.0,"native unsettled floor state")
  ck(domain.ground_material.get_shader_parameter("depth")==(.54 if id=="approach" else 1.0),"transition-specific material strength")
  if id=="woods":ck(domain.resonant_cedars.size()==10,"ten rooted articulated cedar pairs at existing scene anchors")
  var portal=a.world.get_node("Objects/Door_"+str(row.next))
  ck(portal.get_meta("physical_threshold").direction=="memetic" and portal.texture.resource_path.ends_with("vox-fold-dormant.png"),"closed threshold uses canonical illustrated fold")
  var outcrops=a.world.get_node("Objects/ForestUnderstory").get_children().filter(func(k):return k.has_meta("membrane_outcrop"))
  ck(outcrops.size()>0,"existing blocked boulder anchors carry original Memetic artwork")
  await snap(id+"-before")
  ck(s.chapter2_action(row.points[2],"memetic_commit","user://195-visual-test.json").get("ok",false),"actual independent comparison commits")
  a.refresh_field_objects();a.refresh_hud();await process_frame
  ck(domain.settled and s.data.maps[str(s.g.map)]==raw_map,"native truth only controls presentation; map authority unchanged")
  await create_timer(2.05).timeout
  ck(domain.ground_material.get_shader_parameter("settled")>.99,"terrain completes material transition")
  if id=="woods":
   ck(domain.resonant_cedars.all(func(c):return c.open.visible and c.open.self_modulate.a>.99 and not c.closed.visible),"all ten trees physically change to stable manifestation")
  ck(portal.texture.resource_path.ends_with("memetic-portal.png"),"native unlock replaces closed fold with richly rendered open threshold")
  await snap(id+"-settled")
  var reload=load("res://scripts/State.gd").new()
  ck(reload.load_case("user://195-visual-test.json"),"native settled state saved")
  a.queue_free();await process_frame;await process_frame
  a=await create_app(reload)
  domain=a.world.get_node("Objects/MemeticDomainField")
  ck(domain.ground_material.get_shader_parameter("settled")==1.0,"settled environment restored automatically")
  a.queue_free();await process_frame;await process_frame
 print("REGIONAL WORLD ",n," checks ",fail," failures");quit(1 if fail else 0)
