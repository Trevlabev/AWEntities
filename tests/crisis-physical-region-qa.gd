extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func point(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for step in r.steps:
    if not s.step(step.x,step.y):return false
   return s.nearby(id)
 return false
func door(s,to:String)->bool:
 for p in s.map_data().doors:
  if p.to==to and s.door_open(p):
   var r=s.route(Vector2i(p.x,p.y))
   if r.is_empty():return false
   for step in r.steps:
    if not s.step(step.x,step.y):return false
   return s.g.map==to
 return false
func action(s,id:String,a:String,path:String)->Dictionary:
 if not point(s,id):ck(false,"reach "+id);return {}
 var q=s.alder_action(id,a,path);ck(q.get("ok",false),"actual "+id+" / "+a);return q
func _initialize():call_deferred("run")
func run():
 var s=S.new();var path="user://crisis-physical-region.json"
 ck(s.load_case("user://fabula-optional-complete.json"),"actual earned Episode Zero completion")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 var objects=app.world.get_node("Objects")
 for id in ["Obstacle_0","Obstacle_1","Obstacle_2","CrisisEvidenceShelf"]:
  ck(objects.has_node(id) and objects.get_node(id).get_meta("crisis_prop_state")=="base","original aligned intact "+id)
 ck(s.save_case("user://crisis-physical-before.json"),"earned actual pre-crisis fixture")
 var e=s.interference_postcredits(path)
 ck(e.get("id","")=="INT-10","explicit post-credits commits genuine crisis")
 app.begin_interference(e,true);await process_frame
 for pair in [["Obstacle_0","astral"],["Obstacle_1","broken"],["Obstacle_2","damp"],["CrisisEvidenceShelf","astral"]]:
  var n=objects.get_node(pair[0]);ck(n.get_meta("crisis_prop_state")==pair[1] and n.texture.resource_path.contains(pair[1]),"actual persistent original rendered transformation "+pair[0])
 ck(s.interference_acknowledge("INT-10",path),"native witness acknowledgement")
 app.close_panel();app.interference_active_id=""
 ck(s.save_case("user://crisis-physical-after.json"),"earned after-crisis fixture")
 var restored=S.new();ck(restored.load_case(path) and restored.g.interference.committed.has("INT-10"),"crisis persists on reload")
 app.state=restored;app.load_map();await process_frame;objects=app.world.get_node("Objects")
 ck(objects.get_node("Obstacle_1").get_meta("crisis_prop_state")=="broken","settled object projection restored")
 s=restored
 for pair in [["alder-assignment","accept"],["alder-assignment","depart"],["alder-square-report","region_record"],["alder-square-theo","region_commit"]]:
  if not action(s,pair[0],pair[1],path).get("ok",false):quit(1);return
 ck(s.g.map=="alder_square" and s.save_case("user://alder-square-actual.json"),"actual inhabited village route and fixture")
 ck(door(s,"alder_town"),"physically reach Orchard Lane")
 for pair in [["alder-resident","consent"],["alder-receipt","record"],["alder-current-address","record"],["alder-old-address","record"]]:
  if not action(s,pair[0],pair[1],path).get("ok",false):quit(1);return
 ck(s.g.interference.committed.has("INT-07"),"mandatory original old-address observation commits physical discrepancy")
 ck(s.interference_acknowledge("INT-07",path),"witness account acknowledged")
 app.load_map();await process_frame
 ck(app.world.get_node("Objects").has_node("AlderResidualFoundation"),"actual persistent displaced foundation rendered")
 ck(s.save_case("user://alder-address-after.json"),"earned altered address fixture")
 ck(action(s,"alder-theo","compare",path).ok,"real comparative consultation")
 ck(door(s,"alder_trail"),"actual woodland survey map")
 for pair in [["alder-trail-a","region_record"],["alder-trail-b","region_record"]]:
  if not action(s,pair[0],pair[1],path).get("ok",false):quit(1);return
 ck(point(s,"alder-trail-test"),"actual independent boundary test")
 var before=s.g.duplicate(true);ck(not s.alder_action("alder-trail-test","region_wrong",path).ok and before==s.g,"wrong boundary rejected without change")
 ck(s.alder_action("alder-trail-test","region_commit",path).ok,"verified original boundary")
 ck(door(s,"alder_habitat"),"physical native habitat route")
 ck(action(s,"alder-marker","marker",path).ok,"actual guardian marker")
 ck(s.g.interference.committed.has("INT-08"),"mandatory marker test commits changed second boundary")
 ck(s.interference_acknowledge("INT-08",path),"react to witnessed orchard change")
 app.load_map();await process_frame;ck(app.world.get_node("Objects").has_node("AlderDisplacedRoot"),"actual persistent altered root rendered")
 ck(s.save_case("user://alder-orchard-after.json"),"earned altered habitat fixture")
 for pair in [["alder-guardian","observe"],["alder-rhea","challenge"],["alder-guardian","relocate"]]:
  if not action(s,pair[0],pair[1],path).get("ok",false):quit(1);return
 ck(door(s,"alder_town") and action(s,"alder-resident","return",path).ok,"canonical human return and disposition preserved")
 print("CRISIS PHYSICAL REGION ",checks-fails,"/",checks);quit(int(fails>0))
