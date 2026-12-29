extends SceneTree
const State=preload("res://scripts/State.gd")
var app
var fails=0
var checks=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func screenshot(name:String):
 if DisplayServer.get_name()!="headless":
  await process_frame;await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("VISUAL_OUT")+"/"+name+".png")
func run():
 var fixture=OS.get_environment("ARCHIVE_FIXTURE")
 app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case(fixture),"earned Astral Archive save")
 ck(app.state.g.map=="astral_archive" and app.state.set_ecology_enabled(true),"authentic habitat available")
 var s=app.state
 var candidates=[Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]
 var move=Vector2i.ZERO
 for d in candidates:
  if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():
   move=d;break
 ck(move!=Vector2i.ZERO,"legal trail step")
 for i in range(180):
  if not s.habitat_point().is_empty() or s.g.battle!=null:break
  if not s.step(move.x,move.y):break
  move=-move
 var spawn=s.habitat_point()
 ck(not spawn.is_empty() and spawn.entity=="AWE-049","actual Loopling native ecology encounter")
 if spawn.is_empty():quit(1);return
 app.start_case();await process_frame
 ck(app.world.get_node_or_null("Objects/Point_"+str(spawn.id))!=null or app.world.find_child("HabitatManifestation",true,false)!=null,"actual projected field specimen")
 await screenshot("loopling-field")
 for i in range(80):
  var q=s.habitat_point()
  if s.g.battle!=null or q.is_empty():break
  if s.nearby(str(q.id)):
   s.interact(str(q.id));break
  var route=s.route(Vector2i(q.x,q.y))
  if route.is_empty() or route.steps.is_empty():break
  var step=route.steps[0];s.step(step.x,step.y)
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-049","actual native contact battle")
 if s.g.battle!=null:
  app.show_battle();await process_frame
  ck(app.enemy_view.texture is AtlasTexture and app.enemy_view.texture.atlas.resource_path.ends_with("AWE-049-front.png"),"new Loopling in actual combat")
  await screenshot("loopling-combat")
  ck(app.select_battle_pose(app.enemy_view,"action"),"new Loopling action pose consumed")
  await screenshot("loopling-action")
  ck(app.enemy_view.texture is AtlasTexture and app.enemy_view.texture.atlas.resource_path.ends_with("AWE-049-front-action.png"),"retired imagery cannot return during attack")
 # Isolated combat rendering fixture for second family; load exact earned
 # campaign again, then let actual combat engine create an encounter.
 app.clear(app.battle_layer);app.battle_layer=null
 ck(s.load_case(fixture),"restore earned fixture without altered campaign")
 ck(s.begin_battle("AWE-043","wild","Standard Environment",false),"isolated native Bristlet combat fixture")
 app.show_battle();await process_frame
 ck(app.enemy_view.texture is AtlasTexture and app.enemy_view.texture.atlas.resource_path.ends_with("AWE-043-front.png"),"new Bristlet actual combat presentation")
 await screenshot("bristlet-combat")
 ck(app.select_battle_pose(app.enemy_view,"action"),"matching Bristlet action pose")
 await screenshot("bristlet-action")
 print("ENCOUNTER VISUAL QA ",checks," checks / ",fails," failures")
 app.queue_free();await process_frame;quit(1 if fails else 0)
