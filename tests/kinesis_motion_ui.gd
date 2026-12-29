extends SceneTree
const State=preload("res://scripts/State.gd")
const Motion=preload("res://scripts/AffinityImpactAtlas.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(name):
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var state=State.new()
 for id in state.data.affinity.types:
  var fx=Motion.new()
  ck(fx.configure(id,false),"actual 20-frame alpha atlas "+id)
  var initial=fx.region_rect
  fx.set_progress(.55)
  ck(fx.region_rect!=initial and fx.region_rect.size==Vector2(192,192),"bounded frame changes "+id)
  fx.set_progress(1.0)
  ck(fx.region_rect.end==Vector2(960,768),"exact last frame "+id)
  fx.free()
  var static_fx=Motion.new();ck(static_fx.configure(id,true),"reduced-motion alternative "+id);var still=static_fx.region_rect;static_fx.set_progress(1.0);ck(static_fx.region_rect==still,"reduced-motion stays static "+id);static_fx.free()
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var folder=OS.get_environment("HABITAT_FIXTURES")
 if folder.is_empty():folder="/tmp/awe-p6/data/godot/app_userdata/AWEntities- IRREGULAR"
 ck(state.load_case(folder+"/habitat-road-entry.json"),"genuine deployed case")
 m.state=state;m.start_case();await process_frame;m.reduced_scene_motion=false
 ck(state.projection_available(),"existing native projection authority admits actual road position")
 var origin=state.position()
 m.request_projection();await create_timer(.4).timeout
 var curtain=m.screen.get_node_or_null("ProjectionCurtain")
 if DisplayServer.get_name()!="headless":
  ck(is_instance_valid(curtain) and curtain.has_node("KinesisProjectionFilm"),"actual location-neutral transition clip")
  await capture("projection-kinesis")
 for i in range(160):
  if not m.field_transitioning:break
  await create_timer(.035).timeout
 ck(state.g.map=="interstice","canonical sanctuary committed")
 m.request_projection();await create_timer(.35).timeout
 if DisplayServer.get_name()!="headless":
  ck(m.screen.get_node("ProjectionCurtain").has_node("KinesisProjectionFilm"),"independent actual return clip")
  await capture("projection-return-kinesis")
 for i in range(160):
  if not m.field_transitioning:break
  await create_timer(.035).timeout
 ck(state.g.map=="road" and state.position()==origin,"exact physical anchor restored")
 var s=State.new();ck(s.load_case(folder+"/actual-habitat-astral-AWE-016.json"),"genuine Flickit field record")
 m.state=s;m.start_case();await process_frame
 m.handle(s.interact(s.habitat_point().id));await process_frame
 ck(s.g.battle!=null,"actual native battle before impact")
 m.battle_use("move","Tessellate")
 var found=false
 for i in range(100):
  if is_instance_valid(m.battle_effects):
   var impacts=m.battle_effects.find_children("KinesisAffinityImpact","Sprite2D",true,false)
   if not impacts.is_empty():
    found=true;ck(impacts[0].get_meta("AffinityId")=="Patterned","actual technique uses correct affinity atlas");await capture("affinity-impact-patterned");break
  await create_timer(.025).timeout
 ck(found,"actual committed attack displays new Kinesis effect")
 while m.battle_animating:await process_frame
 ck(s.g.battle==null or s.g.battle.turn>0,"actual combat resolved once")
 print("KINESIS MOTION CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
