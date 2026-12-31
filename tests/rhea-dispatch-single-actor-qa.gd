extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=State.new();ck(s.load_case("user://post-training-authentic.json") and s.flag("rival") and not s.flag("deployed"),"actual restart checkpoint from continuous 0.156 run")
 var d=s.map_data().doors.filter(func(x):return x.to=="operations")[0]
 ck(go(s,Vector2i(d.x,d.y)) and s.g.map=="operations","ordinary route into field operations")
 app.state=s;app.reduced_scene_motion=true;app.start_case();app.set_process(false);await process_frame
 var objects=app.world.get_node("Objects")
 var rhea=objects.get_node("Point_rhea-closing") as Sprite2D
 ck(rhea.visible,"native Rhea is visibly present before dispatch")
 var original_pos=rhea.position;var original_texture=rhea.texture
 var deploy=s.map_data().points.filter(func(p):return p.id=="deploy")[0]
 ck(go(s,Vector2i(deploy.x,deploy.y)),"actual route to Mercer")
 app.load_map();await process_frame
 objects=app.world.get_node("Objects");rhea=objects.get_node("Point_rhea-closing") as Sprite2D;original_pos=rhea.position;original_texture=rhea.texture
 var outcome=s.interact("deploy");ck(s.flag("deployed") and outcome.pages.any(func(p):return p.get("sceneAction","")=="rhea_dispatch"),"native real deployment beat")
 app.handle(outcome);await process_frame
 for i in range(15):
  if is_instance_valid(app.scene_director) and rhea.has_meta("ActorMotionKey") and str(rhea.get_meta("ActorMotionKey","")).begins_with("rhea/talk"):break
  if app.page_queue.is_empty():break
  app.advance_page();await process_frame
 var director=app.scene_director
 ck(is_instance_valid(director),"actual scene director applied")
 ck(rhea.visible and director.get_node_or_null("CinematicRhea")==null,"one canonical Rhea visible; no duplicate cinematic Rhea")
 ck(rhea.position==original_pos,"native scene actor stays on existing authored point")
 var before=s.g.duplicate(true);app.close_panel();await process_frame;await process_frame
 ck(is_instance_valid(rhea) and rhea.visible and rhea.position==original_pos and rhea.texture==original_texture,"borrowed native actor restored on dialogue close")
 ck(s.g==before,"presentation cleanup does not mutate durable deployment")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("RHEA DISPATCH SINGLE ACTOR ",checks," checks / ",failures," failures");quit(int(failures>0))
