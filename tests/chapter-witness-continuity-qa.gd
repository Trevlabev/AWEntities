extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,to:String)->bool:
 for p in s.map_data().doors:
  if p.to!=to:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.g.map==to
 return false
func actor(s)->Array:
 return s.field_points().filter(func(p):return p.id in ["chapter2-lena","chapter2-compare"])
func act(s,id:String,a:String,path:String)->bool:
 return go(s,id) and s.chapter2_action(id,a,path).get("ok",false)
func run():
 var path="user://chapter-witness-continuity.json"
 var s=S.new()
 if not s.load_case("user://chapter2-ridge-arrival.json"):
  ck(false,"earned arrival fixture required");quit(1);return
 s.set_ecology_enabled(false)
 ck(actor(s).size()==1 and actor(s)[0].id=="chapter2-lena","one visible Lena on arrival")
 ck(act(s,"chapter2-lena","consent",path),"native witness consents")
 ck(go(s,"chapter2-lena") and s.chapter2_offer("chapter2-lena").message.contains("junction"),"contextual direction to planned physical junction")
 for item in ["chapter2-programme","chapter2-maintenance"]:
  ck(act(s,item,"record",path),"native evidence reached "+item)
 ck(actor(s).size()==1 and actor(s)[0].id=="chapter2-lena","witness remains until third independent source")
 ck(go(s,"chapter2-copy") and s.save_case("user://149-lena-before-motion.json"),"earned pre-walk fixture near third source")
 ck(act(s,"chapter2-copy","record",path),"third source commits")
 ck(actor(s).size()==1 and actor(s)[0].id=="chapter2-compare","one visible Lena at junction")
 var route=S.DirectorateContinuity.walk_route(s,Vector2i(7,17),Vector2i(20,16))
 ck(not route.is_empty() and route[-1]==Vector2i(20,16),"physical witness route exists")
 var origin=Vector2i(7,17)
 for at in route:
  ck(s.valid_cell(at,s.map_data()) and abs(at.x-origin.x)+abs(at.y-origin.y)==1,"adjacent passable movement")
  origin=at
 ck(act(s,"chapter2-compare","conditional",path),"actual native comparison")
 ck(actor(s).size()==1 and actor(s)[0].id=="chapter2-compare","no witness teleport back after comparison")
 ck(s.chapter2_offer("chapter2-compare").message.contains("independent battery"),"new verified-phase context")
 var restored=S.new();ck(restored.load_case(path) and actor(restored).size()==1 and actor(restored)[0].id=="chapter2-compare","legacy save derives correct witness anchor without new fields")
 ck(s.save_case("user://149-ridge-compared.json"),"earned visual fixture")
 var alder=S.new()
 if not alder.load_case("user://alder-orchard-after.json"):
  ck(false,"earned orchard fixture required");quit(1);return
 ck(go(alder,"alder-guardian") and alder.alder_action("alder-guardian","observe",path).ok,"observe actual guardian")
 ck(go(alder,"alder-rhea") and alder.alder_action("alder-rhea","challenge",path).ok,"compare Rhea response")
 ck(go(alder,"alder-guardian") and alder.alder_action("alder-guardian","relocate",path).ok,"genuine peaceful resolution")
 ck(door(alder,"alder_town"),"return to actual inhabited village")
 ck(go(alder,"alder-old-address") and alder.alder_offer("alder-old-address").message.contains("front step is empty"),"post-resolution record matches physical step")
 ck(go(alder,"alder-current-address") and alder.alder_offer("alder-current-address").message.contains("mail is arriving"),"current address testimony updated")
 ck(go(alder,"alder-resident") and alder.alder_action("alder-resident","return",path).ok,"native case closure")
 ck(alder.save_case("user://149-alder-after.json"),"earned aftermath fixture")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=alder;app.reduced_scene_motion=true;app.start_case();await process_frame
 var post=app.world.get_node_or_null("Objects/AlderDuplicatePost");var residual=app.world.get_node_or_null("Objects/AlderResidualFoundation")
 ck(post!=null and not post.visible and residual!=null and residual.visible,"physical post settles; displaced foundation remains as evidence")
 var old=app.world.get_node_or_null("Objects/Marker_alder-old-address")
 ck(old==null or not old.visible,"completed objective flags retired, real scene remains")
 app.state=restored;app.load_map();await process_frame
 var first=app.world.get_node_or_null("Objects/Point_chapter2-lena");var next=app.world.get_node_or_null("Objects/Point_chapter2-compare")
 ck(first!=null and not first.visible and next!=null and next.visible,"render nodes enforce one actual witness after restore")
 ck(next.position==app.foot(Vector2i(20,16)),"witness projected at real junction")
 var trail=S.new()
 ck(trail.load_case("user://alder-address-after.json"),"earned physical trail source")
 ck(go(trail,"alder-theo") and trail.alder_action("alder-theo","compare",path).ok and door(trail,"alder_trail"),"actual survey trail reached")
 app.state=trail;app.load_map();await process_frame
 var stake=app.world.get_node_or_null("Objects/AlderRouteStake_0")
 ck(stake!=null and not stake.get_meta("stable_reference",true),"weathered survey stakes initially unverified")
 ck(trail.save_case("user://149-trail-before.json"),"earned trail visual fixture")
 ck(go(trail,"alder-trail-a") and trail.alder_action("alder-trail-a","region_record",path).ok,"first physical edge measured")
 ck(go(trail,"alder-trail-b") and trail.alder_action("alder-trail-b","region_record",path).ok,"second physical edge measured")
 ck(go(trail,"alder-trail-test"),"reach actual survey instrument")
 var before=trail.g.duplicate(true);ck(not trail.alder_action("alder-trail-test","region_wrong",path).ok and trail.g==before,"bad reference cannot mutate world")
 ck(trail.alder_action("alder-trail-test","region_commit",path).ok,"stable reference independently committed")
 app.refresh_field_objects();await process_frame
 ck(stake!=null and stake.get_meta("stable_reference",false) and stake.modulate==Color.WHITE,"same physical route stakes visibly verified")
 ck(app.world.get_node("Objects/Point_alder-trail-test").texture.resource_path.ends_with("routework-survey.png"),"ordinary surveying equipment, no Astral console")
 ck(trail.save_case("user://149-trail-after.json"),"earned verified trail visual fixture")
 ck(door(trail,"alder_habitat"),"surveyed route supports actual traversal")
 for au in app.find_children("*","AudioStreamPlayer",true,false):au.stop()
 app.queue_free();await process_frame
 print("CHAPTER WITNESS CONTINUITY ",checks-failures,"/",checks);quit(int(failures>0))
