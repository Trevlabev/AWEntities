extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
 else:print("PASS ",msg)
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
func action(s,id:String,a:String,path:String)->bool:
 if not go(s,id):ck(false,"reach "+id+" at "+str(s.g.map));return false
 var r=s.alder_action(id,a,path);ck(r.get("ok",false),"native "+id+" / "+a+" "+str(r.get("message","")))
 if id=="alder-theo" and a=="compare":
  var pages=r.get("pages",[])
  ck(pages.any(func(p):return p.get("role","")=="rao" and str(p.get("text","")).contains("county engineer")),"mandatory Rao confrontation grounded in public stakes")
  ck(pages.any(func(p):return p.get("role","")=="vale" and p.get("vitalityBeat","")=="delight"),"Vale's excited canonical expression selected")
  ck(pages.any(func(p):return p.get("role","")=="elsie" and str(p.text).contains("Usable for who")),"resident challenges the external demand")
 if not str(r.get("manifestation","")).is_empty():ck(s.interference_acknowledge(str(r.manifestation),path),"acknowledge actual witness before proceeding")
 return r.get("ok",false)
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func run():
 var s=State.new()
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned prologue route")
 var path="user://154-trail-before.json"
 for row in [["alder-assignment","accept"],["alder-assignment","depart"],["alder-square-report","region_record"],["alder-square-theo","region_commit"]]:
  if not action(s,row[0],row[1],path):quit(1);return
 ck(door(s,"alder_town"),"walk to original home")
 for row in [["alder-resident","consent"],["alder-receipt","record"],["alder-old-address","record"],["alder-current-address","record"],["alder-theo","compare"]]:
  if not action(s,row[0],row[1],path):quit(1);return
 ck(door(s,"alder_trail"),"native expedition trail")
 for id in ["alder-trail-a","alder-trail-b"]:
  if not action(s,id,"region_record",path):quit(1);return
 ck(go(s,"alder-trail-test"),"reach actual survey console")
 s.save_case(path)
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 var before=s.g.duplicate(true)
 app.interact_world("alder-trail-test");await process_frame
 var tool=app.layer.get_node_or_null("LiveFieldEvidence")
 ck(tool!=null,"physical survey instrument on native console")
 if tool==null:quit(1);return
 ck(not app.layer.has_node("AttestAlderSurvey") and not tool.ready(),"no legacy menu or unplotted record")
 ck(tool.coordinates==[Vector2i(8,10),Vector2i(14,14)],"bearings derived from actual field positions")
 await drag(tool,tool.part_point("FA_BearingPin0"),tool.drop_point(1,"FA_BearingPin0"))
 ck(not tool.filed[0] and not tool.filed[1] and not tool.ready() and s.g==before,"mismatched coordinate is rejected without durable mutation")
 await drag(tool,tool.part_point("FA_BearingPin0"),tool.drop_point(0,"FA_BearingPin0"))
 ck(tool.filed[0] and not tool.filed[1] and not tool.ready(),"first physical record plots separately")
 await drag(tool,tool.part_point("FA_BearingPin1"),tool.drop_point(1,"FA_BearingPin1"))
 ck(tool.filed.all(func(f):return f) and not tool.ready(),"both records without route cannot attest")
 await drag(tool,tool.part_point("FA_Pin"),tool.drop_point(1,"FA_Pin"))
 ck(tool.ready() and tool.reference==1,"new concrete edge may be tested")
 await drag(tool,tool.part_point("FA_Record"),tool.part_point("FA_Record"));await process_frame;await process_frame
 ck(s.g==before,"wrong reference cannot mutate native save")
 tool=app.layer.get_node_or_null("LiveFieldEvidence")
 ck(tool!=null and not tool.ready(),"failed comparison reopens instrument without false attestation")
 await drag(tool,tool.part_point("FA_BearingPin0"),tool.drop_point(0,"FA_BearingPin0"));await drag(tool,tool.part_point("FA_BearingPin1"),tool.drop_point(1,"FA_BearingPin1"))
 await drag(tool,tool.part_point("FA_Pin"),tool.drop_point(0,"FA_Pin"))
 await drag(tool,tool.part_point("FA_Record"),tool.part_point("FA_Record"));await process_frame;await process_frame
 ck(s.g.observations.has("alder_trail_commit"),"actual native route is preserved after physical submission")
 var field=app.world.get_node_or_null("Objects/AlderRouteStake_0")
 ck(field!=null and field.get_meta("stable_reference"),"actual orchard stakes settle as visual consequence")
 ck(not s.alder_offer("alder-trail-test").get("options",[]).any(func(o):return str(o[1])=="region_commit"),"completed console no longer presents stale puzzle")
 var restored=State.new()
 ck(restored.load_case(State.SAVE_PATH) and restored.g.observations.has("alder_trail_commit"),"attested survey remains durable after save reload")
 ck(door(restored,"alder_habitat"),"native orchard gateway opens after restored route")
 app.queue_free();await process_frame
 print("ALDER SURVEY ",checks-failures,"/",checks);quit(int(failures>0))
