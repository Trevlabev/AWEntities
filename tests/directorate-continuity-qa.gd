extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,dest:String)->bool:
 for d in s.map_data().doors:
  if d.to!=dest:continue
  var route=s.route(Vector2i(d.x,d.y))
  for step in route.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==dest
 return false
func verify_documents(app):
 var s=app.state
 var points=s.field_points().filter(func(p):return p.get("research_packet",false))
 for p in points:
  var node=app.world.get_node_or_null("Objects/Point_"+p.id)
  ck(p.has("surface") and node!=null and node.has_meta("physical_document_surface"),"packet visibly placed on actual furniture "+p.id)
  ck(not s.route(Vector2i(p.x,p.y)).is_empty(),"reachable documentary record "+p.id)
func run():
 var s=State.new()
 ck(s.load_case("user://directorate-postcrisis.json"),"earned post-June actual crisis fixture")
 if s.g.map!="operations":quit(1);return
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 await process_frame
 ck(go(s,"deploy"),"Mercer remains reachable at Operations")
 var r=s.interact("deploy")
 ck(r.get("pages",[]).any(func(p):return str(p.text).contains("June") or str(p.text).contains("current")),"current Mercer response recognizes returning recruit")
 ck(not r.get("pages",[]).any(func(p):return str(p.text).contains("East road") or str(p.text).contains("Talk to Mara first")),"no obsolete opening orders")
 var objects=app.world.get_node("Objects")
 var decor=app.world.get_node_or_null("FloorDetails/ArtDirection/Dressing_00")
 ck(decor==null or not decor.visible,"overlapping duplicate archive-cart dressing retired")
 verify_documents(app)
 ck(door(s,"lab"),"native west door to laboratory")
 app.load_map();await process_frame
 var rival=s.field_points().filter(func(p):return p.id=="rival")
 ck(rival.is_empty() or rival[0].asset=="map-console","Rhea is not simultaneously standing at old evaluation spot")
 ck(go(s,"training"),"Vale remains reachable")
 r=s.interact("training")
 ck(not r.get("pages",[]).any(func(p):return str(p.text).contains("Rhea is waiting at the evaluation station")),"no stale lesson after June rescue")
 verify_documents(app)
 ck(door(s,"orientation"),"actual route returns to orientation")
 app.load_map();await process_frame
 ck(not s.point_available("briefing"),"Vale no longer appears at completed briefing")
 ck(door(s,"reception"),"native route returns to reception")
 app.load_map();await process_frame
 ck(not s.point_available("register"),"Mercer does not occupy both reception and Operations")
 verify_documents(app)
 var fresh=State.new()
 ck(fresh.has_method("directorate_handoff"),"native stage-derived physical handoff paths exposed")
 print("DIRECTORATE CONTINUITY ",checks-failures,"/",checks);quit(int(failures>0))
