extends SceneTree
const State=preload("res://scripts/State.gd")
const D=preload("res://scripts/MemeticDomain.gd")
var checks=0
var failures=0
func check(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(p.x,p.y))
   if route.is_empty():return false
   for move in route.steps:
    if not s.step(move.x,move.y):return false
   return s.nearby(id)
 return false
func door(s,dest:String)->bool:
 for d in s.map_data().doors:
  if d.to==dest:
   if not s.door_open(d):return false
   var route=s.route(Vector2i(d.x,d.y))
   if route.is_empty():return false
   for move in route.steps:
    if not s.step(move.x,move.y):return false
   return s.g.map==dest
 return false
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 check(not D.admitted(s.g),"fresh case does not admit Memetic realm")
 if not s.load_case("user://audit-switchback.json"):check(false,"actual earned older follow-up save");quit(1);return
 s.set_ecology_enabled(false)
 check(s.g.map=="switchback_village","earned native village fixture restores")
 var path="user://memetic-domain-proof.json"
 for pair in [["chapter2-relay-lena","relay_consent"],["chapter2-relay-flood_log","relay_record"],["chapter2-relay-rain_gauge","relay_record"],["chapter2-relay-retained_phrase","relay_record"],["chapter2-relay-compare","relay_conditional"]]:
  check(go(s,pair[0]),"physical route "+pair[0])
  if not s.chapter2_action(pair[0],pair[1],path).ok:check(false,"actual "+pair[1]);quit(1);return
 check(D.admitted(s.g),"actual verified Relay 06 native gate")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case()
 for row in D.content().stages:
  if not door(s,row.map):check(false,"physical doorway "+row.map);quit(1);return
  check(true,"physical doorway "+row.map)
  app.load_map();await process_frame
  var domain=app.world.get_node("Objects").get_node_or_null("MemeticDomainField")
  check(domain!=null and not domain.settled,"actual 2.5D transformation projection "+row.map)
  var floor=app.world.get_node_or_null("ContinuousFloor") as Sprite2D
  check(floor!=null and floor.texture.resource_path.contains("floor-memetic-"),"authored native floor "+row.map)
  if row.id=="interior":
   check(not s.valid_cell(Vector2i(17,12),s.map_data()) and domain.closed_span.visible and not domain.bridge.visible,"physical span absent before proof")
  for i in range(2):
   if not go(s,row.points[i]):check(false,"route to independent observation "+row.points[i]);quit(1);return
   check(s.chapter2_action(row.points[i],"memetic_read",path).ok,"record independent reading "+row.receipts[i])
  if not go(s,row.points[2]):check(false,"route to local experiment");quit(1);return
  var b=s.g.duplicate(true)
  check(not s.chapter2_action(row.points[2],"memetic_wrong",path).ok and s.g==b,"incorrect prediction rejected without mutation")
  check(s.save_case("user://memetic-"+row.id+"-before.json"),"earned pre-transformation fixture "+row.id)
  var forward=s.map_data().doors.filter(func(x):return x.to==row.next)[0]
  check(not s.door_open(forward),"unproved spatial route remains closed")
  if row.id in ["studio","archive","chamber"]:
   check(not s.chapter2_action(row.points[2],"memetic_commit",path).ok,"generic choice cannot bypass actual trial")
   var actions=[]
   if row.id=="studio":
    var before_wrong=s.g.duplicate(true)
    check(not s.chapter2_action(row.points[2],"memetic_repeat_prediction",path).ok and s.g==before_wrong,"repeating forecast does not establish separate evidence")
    actions=[[2,"memetic_speak_dark"],[1,"memetic_verify_transcript"]]
   elif row.id=="archive":actions=[[0,"memetic_seal_tape"],[1,"memetic_seal_tape"]]
   else:actions=[[1,"memetic_isolate_receiver"],[0,"memetic_isolate_receiver"]]
   for pair in actions:
    check(go(s,row.points[pair[0]]),"walk to actual instrument")
    check(s.chapter2_action(row.points[pair[0]],pair[1],path).ok,"perform "+pair[1])
    app.refresh_field_objects();await process_frame
    check(domain.trial_marks.count(true)==actions.find(pair)+1 and not domain.settled,"partial physical state before route opens")
    if row.id=="chamber":check(domain.folds.filter(func(f):return not f.dormant.visible).size()==actions.find(pair)+1,"each isolated receiver opens its actual corresponding fold")
    else:check(domain.moving[actions.find(pair)].node.position!=domain.moving[actions.find(pair)].start,"physical intermediate prop changes")
    var partial=State.new();check(partial.load_case(path) and D.trial_keys(row).filter(func(k):return partial.g.observations.has(k)).size()==actions.find(pair)+1,"partial trial save/reload")
   check(go(s,row.points[2]),"return to experiment after operating both instruments")
  var result=s.chapter2_action(row.points[2],"memetic_commit",path)
  if not result.ok:check(false,"native observation commit "+row.id);quit(1);return
  check(result.kind=="dialogue" and s.g.observations.has(row.receipts[2]),"native physical relation committed")
  app.refresh_field_objects();await process_frame
  check(domain.settled and s.door_open(forward),"actual committed environment and native route settle")
  if row.id=="interior":
   check(s.valid_cell(Vector2i(17,12),s.map_data()) and domain.bridge.visible and not domain.closed_span.visible,"actual committed traversable span")
  check(not s.chapter2_action(row.points[2],"memetic_commit",path).ok,"duplicate receipt refused")
  var restored=State.new();check(restored.load_case(path) and D.completed(restored.g,row),"save/reload retains settled relation")
  check(s.save_case("user://memetic-"+row.id+"-after.json"),"earned post-transformation fixture")
  app.load_map();await process_frame
  domain=app.world.get_node("Objects").get_node_or_null("MemeticDomainField")
  check(domain!=null and domain.settled,"map re-entry directly restores visible physical result")
 check(door(s,"relay_gorge"),"actual traversal to native Morrowcall signal locus")
 app.load_map();await process_frame
 check(app.world.get_node_or_null("OutdoorTerrain")==null and app.world.get_node("ContinuousFloor").texture.resource_path.contains("floor-memetic-locus"),"genuinely different native Signal Locus floor")
 check(go(s,"chapter2-relay-morrowcall") and s.save_case("user://memetic-signal-locus.json"),"new full route leads to canonical existing boss")
 check(s.chapter2_action("chapter2-relay-morrowcall","relay_battle",path).ok and s.g.battle.kind=="morrowcall","existing boss authority retained")
 var legacy=State.new()
 check(legacy.load_case("user://audit-gorge-morrowcall.json") and legacy.g.map=="relay_gorge" and legacy.nearby("chapter2-relay-morrowcall"),"legacy earned boss save not reset")
 check(legacy.chapter2_action("chapter2-relay-morrowcall","relay_battle","user://memetic-legacy-boss.json").ok,"legacy native encounter still admitted")
 print("MEMETIC DOMAIN ",checks-failures,"/",checks)
 quit(int(failures>0))
