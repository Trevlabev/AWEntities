extends SceneTree
const State=preload("res://scripts/State.gd")
const A="alder-meridian-case"
const B="chapter2-meridian-case"
const AR="vestigia-meridian-alder-label"
const AP="vestigia-meridian-alder-pause"
const BR="vestigia-meridian-ridge-label"
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(int(p.x),int(p.y)))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func act(s,id:String,action:String,path:String)->Dictionary:
 if not go(s,id):ck(false,"actual route to "+id);return {}
 var r=s.alder_action(id,action,path) if id.begins_with("alder-") else s.chapter2_action(id,action,path)
 ck(r.get("ok",false),"actual "+id+" / "+action)
 return r
func transcript(r:Dictionary)->String:
 return " ".join(r.get("pages",[]).map(func(p):return str(p.text)))
func unchanged(before:Dictionary,after:Dictionary,allowed:Array)->bool:
 var a=before.duplicate(true);var b=after.duplicate(true)
 for key in allowed:a.erase(key);b.erase(key)
 return a==b
func run():
 var s=State.new()
 ck(not s.field_points().any(func(p):return p.id in [A,B]) and not s.vestigia_gate(State.VESTIGIA_RECORDS[AR],s.g),"fresh start suppresses all future Meridian field material")
 ck(s.load_case("user://fabula-optional-complete.json"),"actual earned Episode Zero fixture")
 s.set_ecology_enabled(false)
 if s.g.map=="lab":ck(door(s,"operations"),"reach Operations")
 var path="user://meridian-field-proof.json"
 if not act(s,"alder-assignment","accept",path).get("ok",false) or not act(s,"alder-assignment","depart",path).get("ok",false):quit(1);return
 for pair in [["alder-square-report","region_record"],["alder-square-theo","region_commit"]]:
  if not act(s,pair[0],pair[1],path).get("ok",false):quit(1);return
 ck(door(s,"alder_town"),"native neighborhood route")
 ck(go(s,A) and s.save_case("user://meridian-alder-before.json"),"physical case reachable on free verge, earned pre-contact fixture")
 var offer=s.interact(A)
 ck(offer.get("kind","")=="alderCase" and offer.get("meridian_status","")=="PASSIVE MONITORING","real equipment interaction active")
 ck(not s.alder_action(A,"meridian_pause",path).get("ok",false),"cannot ask pause before reading label")
 var before=s.g.duplicate(true)
 var read=s.alder_action(A,"meridian_read",path)
 ck(read.ok and s.g.observations.has(AR) and not s.g.observations.has(AP),"real label recorded, no false pause")
 ck(unchanged(before,s.g,["observations"]),"only native observation receipt changed; no credit/reward/chapter flag")
 ck("find our own way" in transcript(read),"Rao has actually acted on her threat, not just promised")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame
 var n=app.world.get_node("Objects").get_node_or_null("Point_"+A)
 ck(n!=null and n.visible and n.texture.resource_path.ends_with("meridian-equipment-case.png") and n.has_node("MeridianSeal") and n.get_meta("meridian_status")=="PASSIVE MONITORING","actual native authored case, seal and active lamp")
 app.show_alder_case(s.alder_offer(A));await process_frame
 ck(app.layer.get_node_or_null("MeridianFieldCaseStatus")!=null and app.layer.get_node("MeridianFieldCaseStatus").text=="PASSIVE MONITORING","active status visible without relying on color")
 app.close_panel()
 before=s.g.duplicate(true)
 var pause=s.alder_action(A,"meridian_pause",path)
 ck(pause.ok and s.g.observations.has(AP) and unchanged(before,s.g,["observations"]),"player requests real suspension; only native receipt changes")
 ck("lamp's gone dark" in transcript(pause),"actual authored response matches suspension")
 app.refresh_field_objects();await process_frame
 n=app.world.get_node("Objects").get_node_or_null("Point_"+A)
 ck(n!=null and n.visible and n.get_meta("meridian_status")=="PAUSED" and n.get_node("MeridianStatusLamp").color==Color("#353b3d"),"case remains physically present, committed status lamp goes dark")
 app.show_alder_case(s.alder_offer(A));await process_frame
 ck(app.layer.get_node("MeridianFieldCaseStatus").text=="PAUSED","actual UI explicitly says paused")
 app.close_panel()
 before=s.g.duplicate(true)
 ck(not s.alder_action(A,"meridian_pause",path).get("ok",false) and s.g==before,"duplicate pause blocked")
 var review=s.alder_action(A,"meridian_review",path)
 ck(review.ok and review.pages.size()==2 and s.g==before,"both original records can be reviewed without mutation")
 var t=State.new();ck(t.load_case(path) and t.g.observations.has(AP),"committed suspension survives reload")
 ck(t.field_points().any(func(x):return x.id==A and x.label=="MERIDIAN / PAUSED"),"paused world label persists")
 ck(t.institutional_record(AR).size()>0 and t.institutional_record(AP).size()>0,"both actual native archive documents available")
 ck(t.save_case("user://meridian-alder-paused.json"),"earned paused fixture")
 app.queue_free();await process_frame
 for row in [["alder-resident","consent"],["alder-receipt","record"],["alder-current-address","record"],["alder-old-address","record"],["alder-theo","compare"]]:
  if not act(t,row[0],row[1],path).get("ok",false):quit(1);return
 ck(door(t,"alder_trail"),"native independent survey trail")
 for pair in [["alder-trail-a","region_record"],["alder-trail-b","region_record"],["alder-trail-test","region_commit"]]:
  if not act(t,pair[0],pair[1],path).get("ok",false):quit(1);return
 ck(door(t,"alder_habitat"),"actual orchard entry preserved")
 for row in [["alder-marker","marker"],["alder-guardian","observe"],["alder-rhea","challenge"],["alder-guardian","relocate"]]:
  if not act(t,row[0],row[1],path).get("ok",false):quit(1);return
 ck(door(t,"alder_town"),"return to resident")
 if not act(t,"alder-resident","return",path).get("ok",false):quit(1);return
 ck(door(t,"operations"),"native return to Directorate")
 for row in [["chapter2-assignment","accept"],["chapter2-assignment","depart"]]:
  if not act(t,row[0],row[1],path).get("ok",false):quit(1);return
 ck(not t.field_points().any(func(p):return p.id==B),"ridge device hidden until witness introduction")
 if not act(t,"chapter2-lena","consent",path).get("ok",false):quit(1);return
 ck(go(t,B) and t.save_case("user://meridian-ridge-before.json"),"earned Ridge equipment encounter")
 before=t.g.duplicate(true)
 var ridge=t.chapter2_action(B,"meridian_read",path)
 ck(ridge.ok and t.g.observations.has(BR) and unchanged(before,t.g,["observations"]),"second independent field device filed without changing mission or rewards")
 ck("Alder unit is still paused" in transcript(ridge),"earlier player decision acknowledged in subsequent actual scene")
 ck(t.institutional_record(BR).size()>0,"distinct ridge technical notice in archive")
 for row in [["chapter2-programme","record"],["chapter2-maintenance","record"],["chapter2-copy","record"],["chapter2-compare","conditional"],["chapter2-marker","marker"]]:
  if not act(t,row[0],row[1],path).get("ok",false):quit(1);return
 ck(door(t,"broadcast_station"),"existing station access unchanged")
 for row in [["chapter2-isolate","isolate"],["chapter2-check","check"],["chapter2-tone","tone"],["chapter2-refrain","reconcile"]]:
  if not act(t,row[0],row[1],path).get("ok",false):quit(1);return
 ck(go(t,"chapter2-custody") and t.save_case("user://meridian-custody-before.json"),"earned independent custody choice")
 for choice in ["sealed","anonymized"]:
  var branch=State.new();ck(branch.load_case("user://meridian-custody-before.json"),"reload actual choice")
  var old_money=branch.g.credits
  var end=branch.chapter2_action("chapter2-custody",choice,path)
  ck(end.ok and branch.g.deadAirChapter.custody==choice and branch.g.credits==old_money+25,"canonical "+choice+" closure and one reward")
  ck(("contest that decision" in transcript(end)) if choice=="sealed" else ("submit a request" in transcript(end)),"Rao reacts to actual "+choice+" choice")
  ck(not branch.chapter2_action("chapter2-custody",choice,path).ok,"duplicate closure rejected")
 print("MERIDIAN FIELD ",checks-fails,"/",checks)
 quit(1 if fails else 0)
