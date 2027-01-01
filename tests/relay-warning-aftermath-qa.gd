extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:failures+=1;printerr("FAIL ",what)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(p.x,p.y))
   if route.is_empty():return false
   for step in route.steps:
    if not s.step(step.x,step.y):return false
   return s.nearby(id)
 return false
func door(s,dest:String)->bool:
 for d in s.map_data().doors:
  if d.to!=dest or not s.door_open(d):continue
  var route=s.route(Vector2i(d.x,d.y))
  if route.is_empty():return false
  for step in route.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==dest
 return false
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://expanded-locus-AWE-001.json"),"earned pre-boss save")
 app.start_case();await process_frame
 ck(app.world.get_node("Objects/Point_chapter2-relay-morrowcall").visible,"Morrowcall visible before battle")
 ck(go(s,"chapter2-relay-rest") and s.chapter2_action("chapter2-relay-rest","relay_rest","user://166-aftermath.json").ok,"native recovery")
 ck(go(s,"chapter2-relay-morrowcall") and s.chapter2_action("chapter2-relay-morrowcall","relay_battle","user://166-aftermath.json").ok,"native boss entry")
 var result={}
 for turn in range(75):
  if s.g.battle==null:break
  var b=s.g.battle;var active=int(s.g.active);var p=s.g.party[active]
  var pred=str(s.enemy_intent().get("prediction",""))
  var kind="move";var arg=""
  if p.hp<maxi(14,roundi(p.maxHp*.42)) and s.supply_details("salve",active).usable and pred!="item":
   kind="item";arg="salve"
  elif p.hp<12 and not s.anchored(b,p,false):
   for i in range(s.g.party.size()):
    if i!=active and s.g.party[i].hp>20 and pred!="switch":kind="switch";arg=str(i);break
  if arg.is_empty():
   var best=-1
   for token in s.morrowcall_legal(b):
    if not token.begins_with("move:") or token==pred:continue
    var m=token.trim_prefix("move:");var d=s.move_details(m)
    if not d.allowed or int(d.power)<=0:continue
    var score=int(d.damage)+(2 if str(d.get("effect",""))=="suppress" else 0)
    if score>best:arg=m;best=score
   if arg.is_empty():arg="Guard"
  result=s.action(kind,arg,0)
  if not result.get("ok",false):break
 ck(result.get("won",false) and s.g.deadAirChapter.relay.phase=="resolved","actual earned boss victory")
 if not result.get("won",false):quit(1);return
 app.finish_battle(result,S.Morrow.ID,"move");await process_frame
 ck(not app.world.get_node("Objects/Point_chapter2-relay-morrowcall").visible,"defeated boss immediately gone behind result")
 ck(app.world.get_node("Objects/Point_chapter2-relay-route").visible,"warning circuit immediately available behind result")
 app.close_panel()
 for action in ["relay_preserve","relay_quiet"]:
  ck(s.load_case("user://166-relay-prechoice-AWE-001.json"),"earned branch fixture "+action)
  app.start_case();await process_frame
  ck(go(s,"chapter2-relay-route"),"reach physical route "+action)
  app.interact_world("chapter2-relay-route");await process_frame
  var pick=app.layer.get_node_or_null("Chapter2Action_"+action)
  var confirm=app.layer.get_node_or_null("RelayRouteConfirm")
  ck(app.layer.name=="RelayWarningWorkbench" and pick!=null and confirm!=null,"physical preview exists")
  if pick==null or confirm==null:continue
  ck(confirm.disabled,"no default verdict")
  pick.pressed.emit();await process_frame
  ck(s.g.deadAirChapter.relay.route.is_empty() and not confirm.disabled,"preview does not mutate native route")
  confirm.pressed.emit();await process_frame
  ck(s.g.deadAirChapter.relay.route==action.trim_prefix("relay_"),"commit chosen route")
  app.close_panel()
  var cutoff=app.world.get_node_or_null("Objects/RelayUpperPassageCutoff")
  ck((cutoff!=null and cutoff.visible)==(action=="relay_quiet"),"actual route geometry follows selection")
  var marker=app.world.get_node_or_null("Objects/Marker_chapter2-relay-route")
  ck(marker==null or not marker.visible,"resolved route no longer marked")
  var gauge=app.world.get_node_or_null("Objects/Point_chapter2-relay-route")
  ck(gauge.texture.resource_path.contains("vox-receiver-rack" if action=="relay_preserve" else "vox-copper-terminal"),"actual canonical selected equipment")
  var glow=gauge.get_node_or_null("RelayWarningMeter")
  ck(glow!=null and glow.visible==(action=="relay_preserve"),"live monitor only when retained")
  ck(go(s,"chapter2-relay-return"),"walk to return microphone")
  var delivery=s.chapter2_action("chapter2-relay-return","relay_finish","user://166-aftermath.json")
  ck(delivery.get("ok",false) and s.g.deadAirChapter.relay.delivered,"native delivery")
  ck(delivery.get("pages",[]).size()>=4 and str(delivery.pages[0].text).contains("upper" if action=="relay_preserve" else "lower"),"branch-specific actual delivery")
  ck(not s.chapter2_action("chapter2-relay-return","relay_finish","user://166-aftermath.json").get("ok",false),"delivery cannot repeat")
  ck(s.load_case("user://166-aftermath.json"),"reload completed route")
  app.start_case();await process_frame
  ck(s.g.deadAirChapter.relay.route==action.trim_prefix("relay_"),"route retained after actual reload")
  var m=s.map_data();var upper=Vector2i(-1,-1)
  for y in range(6):
   for x in range(25,31):
    if m.walk[y*int(m.width)+x]:upper=Vector2i(x,y)
  ck(upper.x>=0 and s.valid_cell(upper,m)==(action=="relay_preserve"),"upper passage has actual choice-dependent collision")
  ck(door(s,"switchback_village"),"real lower emergency path remains traversable")
  app.load_map();await process_frame
  ck(go(s,"chapter2-relay-lena"),"return to Lena in village")
  var witness=s.chapter2_offer("chapter2-relay-lena")
  ck(str(witness.get("message","")).contains("upper warning" if action=="relay_preserve" else "lower crossing"),"witness acknowledges local outcome")
  ck(go(s,"chapter2-relay-flood_log"),"inspect flood record")
  var record=s.chapter2_offer("chapter2-relay-flood_log")
  ck(str(record.get("message","")).contains("monitored upper" if action=="relay_preserve" else "lower crossing"),"persistent advisory in historical flood record")
 print("RELAY WARNING AFTERMATH ",checks-failures,"/",checks)
 quit(int(failures>0))
