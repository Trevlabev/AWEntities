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
 var state=State.new();ck(state.load_case("user://episode-zero-qualified-AWE-004.json"),"earned prologue")
 var path="user://154-evidence-before.json"
 for row in [["alder-assignment","accept"],["alder-assignment","depart"],["alder-square-report","region_record"],["alder-square-theo","region_commit"]]:
  if not action(state,row[0],row[1],path):quit(1);return
 ck(door(state,"alder_town"),"actual route")
 for row in [["alder-resident","consent"],["alder-receipt","record"],["alder-old-address","record"],["alder-current-address","record"]]:
  if not action(state,row[0],row[1],path):quit(1);return
 ck(go(state,"alder-theo"),"walk to naturalist")
 state.save_case(path)
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=state;app.reduced_scene_motion=true;app.start_case();await process_frame
 var before=state.g.duplicate(true)
 app.interact_world("alder-theo");await process_frame
 var table=app.layer.get_node_or_null("LiveFieldEvidence");ck(table!=null,"actual dialogue uses physical records")
 if table==null:quit(1);return
 ck(not app.layer.has_node("CompareAlderEvidence") and not table.ready(),"no legacy comparison menu; physical record unavailable while unsorted")
 await drag(table,table.part_point("FA_Record"),table.part_point("FA_Record"))
 ck(state.g==before,"premature physical contact does not commit")
 await drag(table,table.part_point("FA_Card0"),table.drop_point(0))
 ck(not table.ready() and table.feedback.contains("does not"),"receipt cannot independently establish manifestation location")
 ck(state.g==before,"draft does not mutate state")
 await drag(table,table.part_point("FA_Card0"),table.drop_point(1))
 await drag(table,table.part_point("FA_Card1"),table.drop_point(0))
 await drag(table,table.part_point("FA_Card2"),table.drop_point(2))
 ck(table.ready(),"three distinct relations correctly physically sorted")
 await drag(table,table.part_point("FA_Record"),table.part_point("FA_Record"));await process_frame;await process_frame
 ck(state.g.alderBasin.phase=="surveying" and state.flag("alderHabitatOpen"),"actual comparison admits woodland trail")
 ck(app.modal and app.page_queue.any(func(p):return p.get("role","")=="rao"),"actual mandatory Rao conversation staged")
 print("ALDER EVIDENCE TABLE ",checks-failures,"/",checks);quit(int(failures>0))
