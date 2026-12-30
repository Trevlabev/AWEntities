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
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y) or s.g.battle!=null:return false
  return s.g.map==target
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://fabula-optional-complete.json"),"earned episode completion")
 ck(door(app.state,"road") and door(app.state,"motel"),"actual native road and motel door reached")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 var desk=app.world.get_node("Objects/Obstacle_0");var register=app.world.get_node("Objects/Point_registerClue")
 var pos=desk.position;var scale0=desk.scale;var reg=register.texture.resource_path;var original=desk.texture.resource_path
 ck(original.contains("assets/materialis/desk"),"native intact original desk")
 var e=I.by_id("INT-04");var route=app.state.route(I.center(e))
 ck(not route.is_empty(),"reachable local rain site")
 for d in route.steps:
  await app.do_step(d)
  if app.modal:break
 ck(app.state.g.interference.pending==[e.id],"actual local weather committed")
 ck(desk.texture.resource_path.contains("materialis-iii/desk-damp"),"damp desk actually rendered after incident")
 ck(desk.position==pos and desk.scale==scale0 and app.world.has_node("FloorDetails/MaterialisRainDeskPatch"),"contact footprint preserved; patch exists")
 ck(register.texture.resource_path==reg,"readable register genuinely unchanged")
 while app.modal and app.state.g.interference.pending.has(e.id):app.advance_page();await process_frame
 ck(app.state.g.interference.pending.is_empty(),"witness conversation acknowledges")
 app.start_case();await process_frame
 var restored=app.world.get_node("Objects/Obstacle_0")
 ck(restored.texture.resource_path.contains("materialis-iii/desk-damp") and restored.position==pos and restored.scale==scale0 and not app.modal,"settled desk persists on reload without replay")
 var desk_route=app.state.route(Vector2i(4,4))
 for d in desk_route.steps:await app.do_step(d)
 ck(preload("res://scripts/MaterialisDamage.gd").near_desk(app.state),"actual inspection cell is reachable")
 app.interact_world("materialis-desk");await process_frame
 ck(app.modal and app.layer.find_children("*","Label",true,false).any(func(n):return str(n.text).contains("ledger is dry")),"native desk inspection reports physical state")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("MATERIALIS III UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
