extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.load_case(OS.get_environment("FIELD109")) and s.g.map=="hall","load real previously earned Twelve Pines hall record")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.state=s;m.start_case();m.set_process(false);await process_frame
 var actor=m.world.get_node_or_null("Objects/Point_wild22")
 ck(actor is Sprite2D and actor.texture!=null and actor.texture.get_width()>=512,"actual visible field Knocket uses the refined original art")
 for i in range(60):
  if s.nearby("wild22"):break
  var points=s.field_points().filter(func(p):return p.id=="wild22")
  if points.is_empty():break
  var p=points[0];var route=s.route(Vector2i(int(p.x),int(p.y)))
  if route.is_empty() or route.steps.is_empty():break
  var step=route.steps[0]
  if not s.step(step.x,step.y):break
 ck(s.nearby("wild22"),"walk through real legal hall cells to the actual roaming creature")
 var result=s.interact("wild22")
 ck(result.kind=="battle" and s.g.battle!=null and s.g.battle.enemy.id=="AWE-022","actual authored encounter admits Knocket")
 if s.g.battle!=null:
  m.handle(result);await process_frame;await process_frame
  ck(m.enemy_view!=null and m.enemy_view.texture is AtlasTexture and m.enemy_view.texture.atlas.get_width()==768,"actual battle presents high-resolution Knocket")
  var before=JSON.stringify(s.g);var position=m.enemy_view.position;var idle=m.enemy_view.texture
  await m.actor_gesture(m.enemy_view,"strike",-1.0)
  ck(m.enemy_view.texture==idle and m.enemy_view.position==position,"authored action animation restores the actual native battle actor and anchor")
  ck(JSON.stringify(s.g)==before,"the animation was presentation only")
  ck(s.save_case("user://109-earned-knocket-active.json"),"preserve actual admitted Knocket encounter for browser qualification")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("THRESHOLD EARNED FIELD ",checks," checks / ",failures," failures");quit(1 if failures else 0)
