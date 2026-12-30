extends SceneTree
const State=preload("res://scripts/State.gd")
const I=preload("res://scripts/Interference.gd")
var checks=0;var failures=0
func _initialize():call_deferred("run")
func ck(good:bool,msg:String):
 checks+=1
 if good:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func door(s,target:String)->bool:
 for p in s.map_data().doors:
  if p.to!=target:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y) or s.g.battle!=null:return false
  return s.g.map==target
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://fabula-optional-complete.json"),"earned episode completed")
 ck(not I.gate(app.state.g,I.by_id("INT-09")),"callback withheld until independently witnessed lab event")
 ck(door(app.state,"lab"),"native lab route reachable")
 var angle=I.by_id("INT-01")
 var route=app.state.route(I.center(angle));ck(not route.is_empty(),"native angle reachable")
 for d in route.steps:
  if not app.state.step(d.x,d.y):break
 ck(app.state.interference_step("user://callback-earned.json").get("id","")=="INT-01","local INT-01 committed through earned state")
 ck(app.state.interference_acknowledge("INT-01","user://callback-earned.json"),"first witness acknowledged")
 ck(door(app.state,"orientation") and door(app.state,"reception"),"native Directorate return")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 var n=app.world.get_node("Objects/Obstacle_1");var pos=n.position;var scale0=n.scale;var original=n.texture.resource_path
 ck(original.contains("assets/materialis/terminals"),"remote room still intact before witnessing locally")
 var r=app.state.route(I.center(I.by_id("INT-09")))
 ck(not r.is_empty(),"actual terminal incident accessible")
 for d in r.steps:
  await app.do_step(d)
  if app.modal:break
 ck(app.state.g.interference.pending==["INT-09"],"local walkthrough commits follow-up")
 ck(n.texture.resource_path.contains("terminal-astral"),"actual terminal transforms")
 ck(n.position==pos and n.scale==scale0,"unchanged terminal contact and footprint")
 ck(app.world.get_node_or_null("Objects/Point_register")!=null and app.state.point_available("register"),"register service preserved")
 while app.modal and app.state.g.interference.pending.has("INT-09"):app.advance_page();await process_frame
 ck(app.state.g.interference.pending.is_empty(),"acknowledged stage")
 app.start_case();await process_frame
 ck(app.world.get_node("Objects/Obstacle_1").texture.resource_path.contains("terminal-astral") and not app.modal,"local mutation persists without replay")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("MATERIALIS III CALLBACK ",checks," checks / ",failures," failures");quit(1 if failures else 0)
