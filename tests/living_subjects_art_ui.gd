extends SceneTree
const Poses=preload("res://scripts/ActorPoseLibrary.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004");m.state.g.flags.deployed=true
 for role in ["june","inez","cal"]:
  var frames={}
  for pose in ["idle","talk","step","concern"]:
   var t=Poses.pose(role,pose)
   ck(t!=null and t.get_size()==Vector2(144,200),role+" full-resolution "+pose)
   if t!=null:frames[hash(t.get_image().get_data())]=true
  ck(frames.size()==4,role+" has four distinct original poses")
  ck(m.texture("map-"+role).get_size()==Vector2(144,200),role+" uses the corresponding original map sprite")
 for zone in ["astral_approach","astral_vault","dark_street","dark_station","dark_platform","expedition","thirteen"]:
  m.state.visit(zone);m.load_map();await process_frame
  var found=0
  for n in m.world.get_node("Objects").get_children():
   if not n is Sprite2D or not n.has_meta("point"):continue
   if n.get_meta("point").get("asset","") not in ["map-june","map-inez","map-cal"]:continue
   found+=1
   ck(n.texture.get_size()==Vector2(144,200),zone+" projected full-resolution "+n.name)
   ck(is_equal_approx(n.scale.y*n.texture.get_height(),38.0) and n.offset.y==-100,zone+" restored correct world scale and foot alignment "+n.name)
  ck(found>0,zone+" actual actor exists")
 m.close_panel()
 for id in ["AWE-010","AWE-013","AWE-028","AWE-037"]:
  m.state.new_case();m.state.choose("AWE-004");m.state.g.party[0].merge(m.state.unit(id),true);m.state.visit("road");m.state.begin_battle(id,"wild","Standard Environment",false)
  m.load_map();m.show_battle();await process_frame
  var before=JSON.stringify(m.state.g)
  var original=m.ally_view.texture;var enemy=m.enemy_view.texture
  for pair in [[m.ally_view,"back"],[m.enemy_view,"front"]]:
   for pose in ["alert","action"]:
    ck(m.select_battle_pose(pair[0],pose) and pair[0].texture.resource_path.ends_with(id+"-"+pair[1]+"-"+pose+".png"),id+" uses painted "+pair[1]+" "+pose)
  m.ally_view.texture=original;m.configure_creature_pose(m.ally_view,id)
  m.enemy_view.texture=enemy;m.configure_creature_pose(m.enemy_view,id)
  await m.actor_gesture(m.ally_view,"strike",1.0)
  ck(m.ally_view.texture==original and JSON.stringify(m.state.g)==before,id+" action pose restores idle without state changes")
  m.reduced_scene_motion=true;await m.actor_gesture(m.enemy_view,"strike",-1.0)
  ck(m.enemy_view.texture==enemy,id+" reduced-motion preserves static art")
  m.reduced_scene_motion=false
 m.queue_free();await process_frame;quit(1 if fails else 0)
