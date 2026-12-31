extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,t:Vector2i)->bool:
 var route=s.route(t)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var s=State.new();ck(s.load_case("user://motel-register-authentic.json") and s.g.map=="motel" and s.g.evidence.has("register") and not s.flag("roomAccess"),"actual exported motel checkpoint from continuous run")
 var hall=s.map_data().doors.filter(func(x):return x.to=="hall")[0]
 ck(go(s,Vector2i(hall.x,hall.y)) and s.g.map=="hall","ordinary route into real guest corridor")
 var radio=s.field_points().filter(func(p):return p.id=="broadcastClue")[0]
 ck(go(s,Vector2i(radio.x,radio.y)),"actually approach corridor radio")
 ck(s.save_case("user://hall-radio-before-candidate.json"),"earned pre-radio candidate fixture")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();app.set_process(false);await process_frame
 var outcome=s.interact("broadcastClue")
 ck(s.flag("roomAccess") and outcome.kind=="liminalRadio" and outcome.pages.any(func(p):return p.get("sceneAction","")=="rhea_hall"),"real third clue exposes threshold and Rhea scene")
 app.handle(outcome);await process_frame
 var objects=app.world.get_node("Objects")
 var actor=objects.get_node("Point_rhea-midpoint") as Sprite2D
 ck(actor.visible,"actual newly admitted midpoint field actor exists")
 var origin=actor.position;var original=actor.texture
 for i in range(10):
  if is_instance_valid(app.scene_director) and app.scene_director.rhea==actor:break
  if app.page_queue.is_empty():break
  app.advance_page();await process_frame
 var director=app.scene_director
 ck(is_instance_valid(director) and director.rhea==actor and actor.visible,"scripted radio dialogue uses actual native Rhea")
 ck(director.get_node_or_null("CinematicRhea")==null,"no second visible Rhea clone")
 ck(actor.position!=origin,"native Rhea takes the existing cinematic blocking")
 var before=s.g.duplicate(true);app.close_panel();await process_frame;await process_frame
 ck(is_instance_valid(actor) and actor.visible and actor.position==origin and actor.texture==original,"actual midpoint location and sprite restored on dialogue close")
 ck(s.g==before and s.flag("roomAccess"),"presentation cleanup preserves actual room revelation")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("RHEA CORRIDOR SINGLE ACTOR ",checks," checks / ",failures," failures");quit(int(failures>0))
