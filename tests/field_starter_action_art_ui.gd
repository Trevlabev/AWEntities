extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if not ok:fails+=1;push_error("FAIL "+msg)
 else:print("PASS "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate()
 root.add_child(m);await process_frame
 for id in ["AWE-001","AWE-004","AWE-007"]:
  m.state.new_case();m.start_case();m.state.choose(id);m.state.visit("road");m.state.begin_battle(id,"wild","Standard Environment",false);m.load_map();m.show_battle();await process_frame
  var before=JSON.stringify(m.state.g)
  var original=m.ally_view.texture
  var original_enemy=m.enemy_view.texture
  ck(m.select_battle_pose(m.ally_view,"alert") and m.ally_view.texture.resource_path.ends_with(id+"-back-alert.png"),id+" rear anticipation art")
  ck(m.select_battle_pose(m.ally_view,"action") and m.ally_view.texture.resource_path.ends_with(id+"-back-action.png"),id+" rear attack art")
  ck(m.select_battle_pose(m.enemy_view,"alert") and m.enemy_view.texture.resource_path.ends_with(id+"-front-alert.png"),id+" front anticipation art")
  ck(m.select_battle_pose(m.enemy_view,"action") and m.enemy_view.texture.resource_path.ends_with(id+"-front-action.png"),id+" front action art")
  m.ally_view.texture=original;m.configure_creature_pose(m.ally_view,id)
  m.enemy_view.texture=original_enemy;m.configure_creature_pose(m.enemy_view,id)
  await m.actor_gesture(m.ally_view,"strike",1.0)
  ck(m.ally_view.texture==original,id+" animation restores exact static artwork")
  ck(before==JSON.stringify(m.state.g),id+" new visuals do not change canonical campaign or mechanical state")
  m.reduced_scene_motion=true
  await m.actor_gesture(m.enemy_view,"strike",-1.0)
  ck(m.enemy_view.texture==original_enemy,id+" reduced motion preserves static art")
  m.reduced_scene_motion=false
 m.queue_free();await process_frame;quit(1 if fails else 0)
