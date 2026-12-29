extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func path_for(t:Texture2D)->String:return t.atlas.resource_path if t is AtlasTexture else t.resource_path
func run():
 var folder=OS.get_environment("INVERSE_FIXTURES")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 for row in [["dark_street","AWE-083"],["dark_underpass","AWE-084"]]:
  var s=State.new();ck(s.load_case(folder+"/actual-habitat-"+row[0]+"-"+row[1]+".json"),"earned field fixture "+row[1])
  app.state=s;app.start_case();await process_frame
  var p=s.habitat_point()
  ck(p.entity==row[1],"correct visible roaming specimen "+row[1])
  var actor=app.world.get_node("Objects/HabitatManifestation")
  ck(actor.texture.resource_path.ends_with(p.asset+".png"),"actual field sprite")
  app.show_field_reading(p.id);await process_frame
  var button=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="APPROACH")[0]
  button.pressed.emit();await create_timer(.6).timeout
  ck(s.g.battle!=null and s.g.battle.enemy.id==row[1],"actual encounter presented")
  ck(is_instance_valid(app.battle_layer.get_node_or_null("EncounterPhenomenonVisual")),"inverse flame field visual exists")
  var original=app.enemy_view.texture;var before=s.portable_record()
  ck(app.select_battle_pose(app.enemy_view,"alert") and path_for(app.enemy_view.texture).ends_with(row[1]+"-front-alert.png"),"original front preparation pose")
  ck(app.select_battle_pose(app.enemy_view,"action") and path_for(app.enemy_view.texture).ends_with(row[1]+"-front-action.png"),"original front action pose")
  ck(app.enemy_view.texture.get_size()==original.get_size(),"shared crop prevents pose resize")
  app.enemy_view.texture=original;app.configure_creature_pose(app.enemy_view,row[1]);await app.actor_gesture(app.enemy_view,"strike",-1)
  ck(app.enemy_view.texture==original and s.portable_record()==before,"actual animation recovers without mutating battle")
  ck(app.inverse_flame_pose(row[1],"back","alert").get_size()==app.inverse_flame_pose(row[1],"back","action").get_size(),"rear pose framing also consistent")
  app.reduced_scene_motion=true;await app.actor_gesture(app.enemy_view,"strike",-1)
  ck(app.enemy_view.texture==original,"reduced motion preserves idle")
  app.reduced_scene_motion=false;app.clear(app.battle_layer);await process_frame
 print("INVERSE MOTION UI ",checks," checks ",fails," failures");quit(1 if fails else 0)
