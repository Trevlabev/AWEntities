extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func capture(n):
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://"+n+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var base=OS.get_environment("HABITAT_FIXTURES")
 if base.is_empty():base="/tmp/awe-p6/data/godot/app_userdata/AWEntities- IRREGULAR"
 for spec in [["astral","AWE-016"],["dark_street","AWE-085"],["dark_street","AWE-093"]]:
  var s=State.new()
  ck(s.load_case(base+"/actual-habitat-"+spec[0]+"-"+spec[1]+".json"),"actual observed encounter fixture "+spec[1])
  m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
  var point=s.habitat_point()
  ck(point.entity==spec[1] and s.nearby(point.id),"real habitat point and proximity "+spec[1])
  var actor=m.world.get_node("Objects/HabitatManifestation")
  ck(actor.texture.resource_path.ends_with(point.asset+".png"),"native new sprite resource "+spec[1])
  await capture("species-"+spec[1]+"-field")
  m.show_field_reading(point.id);await process_frame
  ck(m.layer.name=="FieldPhenomenon","authored field reading presentation "+spec[1])
  await capture("species-"+spec[1]+"-reading")
  var button=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="APPROACH")[0]
  button.pressed.emit();await create_timer(.6).timeout
  ck(s.g.battle!=null and s.g.battle.enemy.id==spec[1],"battle opened with correct species")
  ck(is_instance_valid(m.enemy_view) and str(m.enemy_view.get_meta("CreatureArtId",""))==spec[1],"correct actual battle artwork "+spec[1])
  ck(is_instance_valid(m.battle_layer.get_node_or_null("EncounterPhenomenonVisual")),"distinct battle phenomenon layer")
  await capture("species-"+spec[1]+"-battle")
  # Clear the completed isolated fixture before testing another.
  m.clear(m.battle_layer);await process_frame
 print("SPECIES UI CHECKS ",checks," FAILURES ",fails);quit(1 if fails else 0)
