extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
const SLOT="user://170-ordinary-physical.json"
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String)->bool:
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
 return ok
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var q=s.route(Vector2i(p.x,p.y))
   if q.is_empty():return false
   for d in q.steps:
    if not s.step(d.x,d.y):return false
   return s.nearby(id)
 return false
func door(s,id:String)->bool:
 for d in s.map_data().doors:
  if d.to==id and s.door_open(d):
   var q=s.route(Vector2i(d.x,d.y))
   if q.is_empty():return false
   for step in q.steps:
    if not s.step(step.x,step.y):return false
   return s.g.map==id
 return false
func ground(s,id:String)->bool:
 var maps=["reception","orientation","lab","operations"]
 var start=maps.find(s.g.map);var end=maps.find(id)
 if start<0 or end<0:return false
 while start!=end:
  start+=1 if end>start else -1
  if not door(s,maps[start]):return false
 return true
func spoken(result:Dictionary,role:String,term:String)->bool:
 return result.get("pages",[]).any(func(p):return p.get("role","")==role and p.get("text","").contains(term))
func act(s,kind:String,id:String,a:String)->Dictionary:
 if kind=="ordinary":
  var row=State.OrdinaryHours.STATIONS.filter(func(p):return p.id==id)
  if row.size()!=1 or not ground(s,row[0].map):ck(false,"reach map for "+id);return {}
 if not go(s,id):ck(false,"reach native point "+id);return {}
 var q=s.ordinary_hours_action(id,a,SLOT) if kind=="ordinary" else s.alder_action(id,a,SLOT) if kind=="alder" else s.chapter2_action(id,a,SLOT)
 ck(q.get("ok",false),kind+" "+id+" "+a)
 if not str(q.get("manifestation","")).is_empty():ck(s.interference_acknowledge(q.manifestation,SLOT),"acknowledge committed local witness")
 return q
func run():
 var s=State.new()
 if not ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned post-June record"):quit(1);return
 s.set_ecology_enabled(false)
 var event=s.interference_postcredits(SLOT)
 ck(event.get("id")=="INT-10" and s.interference_acknowledge("INT-10",SLOT),"earned postcredit witness")
 ck(s.start_next_chapter("ordinary",SLOT).ok,"native ordinary assignment begins")
 for r in State.OrdinaryHours.RECORDS:
  act(s,"ordinary","ordinary-"+r,"inspect")
  act(s,"ordinary","ordinary-"+r,State.OrdinaryHours.CLASSIFICATION[r])
 ck(act(s,"ordinary","ordinary-lab","control").ok,"known control verified")
 ck(ground(s,"orientation") and go(s,"ordinary-panel"),"reach device in actual room")
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 ck(State.OrdinaryHours.objective(s.g).contains("return lamp"),"short actionable controlled objective")
 var prior=s.g.duplicate(true)
 var offer=s.ordinary_hours_offer("ordinary-panel")
 app.show_ordinary_hours_panel(offer);await process_frame
 var disabled=app.layer.get_node_or_null("OrdinaryAction_test")
 ck(app.layer.name=="OrdinaryDesignationInstrument","actual rendered device inspection rather than generic text panel")
 ck(is_instance_valid(app.layer.get_node_or_null("DesignationDevice")),"original physical designation panel artwork")
 ck(is_instance_valid(disabled) and disabled.disabled,"device disabled before verified independent consent and marker")
 if is_instance_valid(disabled):disabled.pressed.emit()
 ck(s.g==prior,"disabled device changes no gameplay state")
 app.close_panel()
 act(s,"ordinary","ordinary-employee","consent")
 act(s,"ordinary","ordinary-marker","marker")
 ck(go(s,"ordinary-panel"),"reachable verified panel")
 app.refresh_field_objects();app.refresh_hud()
 ck(s.save_case("user://170-before-device.json"),"genuine before-device fixture saved")
 app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-panel"));await process_frame
 var test=app.layer.get_node_or_null("OrdinaryAction_test")
 ck(is_instance_valid(test) and not test.disabled,"actual instrument enabled by native prerequisites")
 if not is_instance_valid(test):quit(1);return
 test.pressed.emit();await process_frame
 ck(s.g.ordinaryHours.phase=="manifested","pressing rendered control commits native manifestation")
 ck(State.OrdinaryHours.objective(s.g).contains("badge down"),"actual manifestation directs player to Maren")
 var threshold=app.world.get_node_or_null("Objects/OrdinaryOfficeThreshold")
 ck(is_instance_valid(threshold) and threshold.visible,"committed room now visible in the actual field")
 ck(is_instance_valid(threshold) and threshold.get_node_or_null("OfficeAperture")!=null,"existing authored office artwork is projected in world")
 ck(s.save_case("user://170-after-device.json"),"genuine manifested save")
 app.close_panel();app.load_map();await process_frame
 threshold=app.world.get_node_or_null("Objects/OrdinaryOfficeThreshold")
 ck(is_instance_valid(threshold) and threshold.visible,"manifested opening remains after map reconstruction")
 ck(s.load_case("user://170-after-device.json"),"native manifested record reload")
 app.load_map();await process_frame
 threshold=app.world.get_node_or_null("Objects/OrdinaryOfficeThreshold")
 ck(is_instance_valid(threshold) and threshold.visible,"reduced motion reload shows correct settled opening")
 app.show_ordinary_hours_panel(s.ordinary_hours_offer("ordinary-panel"));await process_frame
 var shut=app.layer.get_node_or_null("OrdinaryAction_retreat")
 ck(is_instance_valid(shut) and not shut.disabled,"same physical control available to disconnect")
 if is_instance_valid(shut):shut.pressed.emit();await process_frame
 ck(s.g.ordinaryHours.phase=="controlled" and not s.g.ordinaryHours.return_verified and not s.g.ordinaryHours.consent,"native retreat resets prerequisites")
 threshold=app.world.get_node_or_null("Objects/OrdinaryOfficeThreshold")
 ck(not is_instance_valid(threshold) or not threshold.visible,"physical office closes after retreat")
 ck(s.save_case("user://170-retreated.json"),"genuine closed field saved")
 app.queue_free();await process_frame
 print("ORDINARY PHYSICAL DEVICE ",checks-fails,"/",checks)
 quit(int(fails>0))
