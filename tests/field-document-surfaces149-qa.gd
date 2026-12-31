extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func door(s,to:String)->bool:
 for p in s.map_data().doors:
  if p.to!=to:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.g.map==to
 return false
func qualify(app,s,map):
 app.state=s;app.load_map();await process_frame
 var points=s.field_points().filter(func(p):return p.get("research_packet",false) and p.has("surface"))
 ck(not points.is_empty(),"active records in "+map)
 for p in points:
  var obj=app.world.get_node_or_null("Objects/Point_"+p.id)
  ck(obj!=null and obj.has_meta("physical_document_surface"),"physically mounted "+p.id)
  ck(not s.route(Vector2i(p.x,p.y)).is_empty(),"reachable original record "+p.id)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame;app.reduced_scene_motion=true
 var s=S.new();ck(s.load_case("user://chapter-before-thirteen.json"),"earned hall source");s.set_ecology_enabled(false);ck(door(s,"motel"),"native walk into motel")
 app.state=s;app.start_case();await process_frame;await qualify(app,s,"motel")
 var available=s.field_points().filter(func(p):return p.get("research_packet",false) and p.has("surface"))
 if not available.is_empty():
  var p=available[0];var r=s.route(Vector2i(p.x,p.y));for d in r.steps:s.step(d.x,d.y)
  var result=s.recover_vestigia_packet(p.id,"user://149-document-recovery.json")
  ck(not result.is_empty(),"actual physically mounted document recovered");app.refresh_field_objects();await process_frame
  ck(app.world.get_node_or_null("Objects/Point_"+p.id)==null,"collected folio removed without altering surface")
 for au in app.find_children("*","AudioStreamPlayer",true,false):au.stop()
 app.queue_free();await process_frame;print("FIELD DOCUMENT MOUNTS ",checks-failures,"/",checks);quit(int(failures>0))
