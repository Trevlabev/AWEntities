extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=State.new()
 var base=OS.get_environment("HABITAT_FIXTURES")
 ck(s.load_case(base+"/habitat-road-entry.json"),"actual native road entry")
 m.state=s;m.start_case();await process_frame;m.reduced_scene_motion=true
 ck(m.world.get_node("Objects").get_node_or_null("HabitatManifestation")==null,"no fake spawn at entry")
 await capture("habitat-before-walk")
 for i in range(90):
  if not s.habitat_point().is_empty():break
  for d in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if i%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
   var pos=s.position()+d
   if s.door_at(pos).is_empty() and s.point_at(pos).is_empty() and s.valid_cell(pos,s.map_data()):
    await m.do_step(d);await process_frame;break
 var spawn=s.habitat_point()
 ck(not spawn.is_empty(),"actual native walking yields manifestation")
 if spawn.is_empty():quit(1);return
 var actor=m.world.get_node("Objects/HabitatManifestation")
 ck(actor.get_meta("point").id==spawn.id and actor.texture.resource_path.ends_with(spawn.asset+".png"),"visible matching original sprite")
 ck(actor.position.distance_to(m.foot(Vector2i(spawn.x,spawn.y)))<.01,"real visible coordinates")
 await capture("habitat-actual-spawn")
 # Approach the current cell, not a stale spawn coordinate. The player
 # can inspect a moving entity from an adjacent tile before contact.
 for i in range(60):
  if s.nearby(spawn.id) or s.g.battle!=null:break
  var current=s.habitat_point()
  if current.is_empty():break
  var route=s.route(Vector2i(current.x,current.y))
  if route.is_empty() or route.steps.is_empty():break
  var dir=route.steps[0]
  if not s.point_at(s.position()+dir).is_empty():break
  await m.do_step(dir);await process_frame
 ck(s.g.battle==null,"approach preserves optional observation before collision")
 ck(s.nearby(spawn.id),"actual walking to manifestation")
 await capture("habitat-near")
 m.partner_action();await process_frame
 ck(m.layer.name=="FieldPhenomenon","actual field observation panel")
 await capture("habitat-observation")
 var observe=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="OBSERVE WITH PARTNER")
 ck(observe.size()==1,"actual record control")
 if observe.size()!=1:quit(1);return
 observe[0].pressed.emit();await process_frame
 ck(s.g.ecology.regions.road.spawn.read,"native control records this spawn")
 await capture("habitat-observed")
 m.close_panel();await process_frame
 m.show_presentation_settings();await process_frame
 var toggle=m.layer.get_node("HabitatEcologyToggle")
 ck(toggle.text.contains("ON"),"visible encounter option")
 toggle.pressed.emit();await process_frame
 ck(not s.g.ecology.enabled and m.world.get_node("Objects").get_node_or_null("HabitatManifestation")==null,"native preference hides optional creature")
 await capture("habitat-disabled")
 m.layer.get_node("HabitatEcologyToggle").pressed.emit();await process_frame
 ck(s.g.ecology.enabled and m.world.get_node("Objects").get_node_or_null("HabitatManifestation")!=null,"native preference restores exact creature")
 m.close_panel();await process_frame
 m.show_field_reading(spawn.id);await process_frame
 var approach=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="APPROACH")
 ck(approach.size()==1,"actual approach control")
 if approach.size()!=1:quit(1);return
 approach[0].pressed.emit();await create_timer(.6).timeout
 ck(s.g.battle!=null and s.g.battle.enemy.id==spawn.entity,"actual encounter scene")
 await capture("habitat-battle")
 ck(s.g.ecology.regions.road.spawn==null,"manifestation consumed once")
 print("HABITAT UI CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
