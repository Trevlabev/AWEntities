extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func fixture(name:String):
 var s=State.new()
 ck(s.load_case("user://"+name+".json"),"earned fixture "+name)
 s.set_ecology_enabled(false)
 return s
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target or not s.door_open(d):continue
  var r=s.route(Vector2i(d.x,d.y))
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func setup(s):
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 ck(is_instance_valid(app.world) and app.world.has_node("CoherenceFieldLoops"),"actual Main renders "+str(s.g.map))
 return app
func clean(app):
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame;await process_frame
func run():
 var s=fixture("directorate-first-exit")
 var app=await setup(s)
 var loop=app.world.get_node("CoherenceFieldLoops")
 ck(loop.spots.has("desk_dust"),"reception actual desk dust cue exists")
 var desk=app.world.get_node("Objects/Obstacle_0")
 ck(loop.bound_anchors.get("desk_dust")==desk and loop.spots.desk_dust.visible,"reception cue follows live desk")
 await clean(app)
 s=fixture("chapter-before-rhea");app=await setup(s)
 loop=app.world.get_node("CoherenceFieldLoops")
 var bench=app.world.get_node("Objects/Obstacle_3")
 ck(loop.spots.has("desk_dust") and loop.bound_anchors.get("desk_dust")==bench,"lab cue follows authored actual bench")
 await clean(app)
 s=fixture("episode-zero-qualified-AWE-004")
 ck(door(s,"road"),"actual ordinary route to roadside")
 if s.g.map=="road":
  app=await setup(s);loop=app.world.get_node("CoherenceFieldLoops")
  var lodge=app.world.get_node("Objects/Door_motel")
  ck(loop.spots.has("motel_neon") and loop.bound_anchors.get("motel_neon")==lodge,"live road facade owns motel neon")
  var texel=lodge.offset+lodge.texture.get_size()*Vector2(.785,.12)
  if lodge.centered:texel-=lodge.texture.get_size()*.5
  ck(loop.spots.motel_neon.global_position.distance_to(lodge.to_global(texel))<.1,"neon mapped to actual painted roof sign")
  ck(loop.get_index()>app.world.get_node("Objects").get_index(),"neon draws over facade")
  await clean(app)
 s=fixture("return-underpass-before");app=await setup(s)
 loop=app.world.get_node("CoherenceFieldLoops")
 ck(loop.spots.has("dark_seep") and loop.spots.dark_seep.visible,"darkness visible before light commitment")
 var projection=app.world.get_node_or_null("FloorDetails/DarkFieldProjection")
 ck(projection!=null and not projection.get_meta("committed_walkable",true),"no physical bridge before light")
 await clean(app)
 s=fixture("return-underpass-bridge");app=await setup(s)
 loop=app.world.get_node("CoherenceFieldLoops")
 projection=app.world.get_node_or_null("FloorDetails/DarkFieldProjection")
 ck(loop.spots.has("dark_seep") and not loop.spots.dark_seep.visible,"committed light extinguishes seep on reload")
 ck(projection!=null and projection.get_meta("committed_walkable",false) and projection.get_children().filter(func(n):return str(n.name).begins_with("Grate_")).size()==10,"actual ten physical bridge slabs render on earned save")
 await clean(app)
 await create_timer(.6).timeout
 print("ACTUAL MAP INTEGRATION ",checks-failures,"/",checks);quit(int(failures>0))
