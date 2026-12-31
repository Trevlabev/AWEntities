extends SceneTree
const S=preload("res://scripts/State.gd")
var passed=0
var failed=0
func ck(ok:bool,why:String):
 if ok:passed+=1;print("PASS ",why)
 else:failed+=1;push_error(why)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var pts=s.field_points().filter(func(p):return p.id==id)
 return pts.size()==1 and go(s,Vector2i(pts[0].x,pts[0].y)) and s.nearby(id)
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to and s.door_open(d):return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func run():
 for item in [["return-before-rupture.json","office","wild62","AWE-062","inscribe:cadence",6],["return-gallery-bridge.json","astral_gallery","gallery-wild24","AWE-024","inscribe:origin",10]]:
  var s=S.new()
  if not ck_load(s,item[0]):continue
  s.set_ecology_enabled(false)
  if s.g.map!=item[1]:ck(door(s,item[1]),"ordinary door to "+item[1])
  var key=item[1]+":"+item[2]
  ck(near(s,item[2]),"reachable canonical individual "+key)
  var original=s.g.duplicate(true)
  ck(s.start_direct_exposure(key).is_empty() and s.g==original,"no ritual without actual field reading "+key)
  if s.direct_exposure_active():continue
  ck(s.read_field_phenomenon(item[2]).get("ok",false),"partner observes living phenomenon "+key)
  ck(s.field_phenomenon_details(item[2]).get("direct_ritual",false),"player offered optional direct ritual after reading "+key)
  var encounter=s.g.duplicate(true)
  var old=s.interact(item[2])
  ck(old.get("kind")=="battle" and s.g.battle!=null and int(s.g.battle.enemy.level)==int(item[5]),"original partner combat and level remain "+key)
  ck(s.save_case("user://witness-ordinary-"+item[1]+".json"),"ordinary partner battle still saves "+key)
  var ordinary=S.new()
  ck(ordinary.load_case("user://witness-ordinary-"+item[1]+".json") and ordinary.g.battle!=null and int(ordinary.g.battle.enemy.level)==int(item[5]),"alternate ordinary battle survives reload "+key)
  s.g=encounter
  ck(s.start_direct_exposure(key).get("ok",false),"native direct ritual admission "+key)
  if not s.direct_exposure_active():continue
  var count=s.g.party.size()+s.g.reserve.size()
  var originals=s.g.party.duplicate(true)
  ck(s.direct_exposure_action("withdraw").get("status")=="withdrawn" and s.g.party==originals and not s.g.directExposure.resolved.has(key),"withdraw costs no partner and makes no acquisition "+key)
  ck(s.start_direct_exposure(key).get("ok",false),"retry after withdrawal "+key)
  var status=""
  for j in range(24):
   var bad=s.direct_exposure_action("seal")
   status=str(bad.get("status",""))
   if status!="active":break
  ck(status=="blackout" and not s.direct_exposure_active() and s.g.party==originals and s.g.party.size()+s.g.reserve.size()==count,"premature seals cause real recruit blackout, no partner injury or reward "+key)
  ck(near(s,item[2]) and s.start_direct_exposure(key).get("ok",false),"walk back to actual manifestation after blackout "+key)
  ck(s.direct_exposure_action("observe").get("status")=="active","observed actual exposure "+key)
  ck(s.direct_exposure_action(item[4]).get("status")=="active","interpreted actual evidence "+key)
  ck(s.save_case("user://witness-mid-"+item[1]+".json"),"mid-ritual save "+key)
  var reload=S.new()
  ck(reload.load_case("user://witness-mid-"+item[1]+".json") and reload.direct_exposure_details().get("relations",[]).has("inscribe"),"receipt survives save and reload "+key)
  if reload.direct_exposure_active():s=reload
  for action in ["ground","anchor","attune","seal"]:
   var r=s.direct_exposure_action(action);ck(r.get("ok",false),"action "+action+" "+key)
  ck(not s.direct_exposure_active() and s.g.directExposure.resolved.has(key) and s.g.fieldPopulation.resolved.get(key)=="contained","binding updates receipt and removes exact field individual "+key)
  ck(s.g.party.size()+s.g.reserve.size()==count+1 and s.g.research[item[3]].proof.get("direct_ritual",false),"one acquired creature and native research proof "+key)
  ck(s.g.party.slice(0,originals.size())==originals,"recruit exposures do not damage partners "+key)
  ck(s.save_case("user://witness-complete-"+item[1]+".json"),"completed ritual save "+key)
  var finished=S.new()
  ck(finished.load_case("user://witness-complete-"+item[1]+".json") and not finished.point_available(item[2]),"contained individual remains absent on reload "+key)
  ck(finished.start_direct_exposure(key).is_empty(),"no duplicate binding from same individual "+key)
 # Do not fabricate a mobile position. Let the native patrol move the
 # authored individual while the recruit walks actual traversable cells.
 var mobile=S.new()
 ck(ck_load(mobile,"return-before-rupture.json"),"earned mobile fixture")
 mobile.set_ecology_enabled(true)
 ck(door(mobile,"office"),"enter office with active ecology")
 ck(go(mobile,Vector2i(7,6)),"walk to observation distance")
 for i in range(12):
  if mobile.g.fieldPopulation.positions.has("office:wild62"):break
  var v=Vector2i(8,6) if i%2==0 else Vector2i(7,6)
  if not go(mobile,v):break
 ck(mobile.g.fieldPopulation.positions.has("office:wild62"),"native patrol moved Dialgeist from authored position")
 for i in range(6):
  if near(mobile,"wild62"):break
 ck(mobile.nearby("wild62"),"follow roaming individual to its actual displaced cell")
 ck(mobile.read_field_phenomenon("wild62").get("ok",false),"observe genuinely mobile Dialgeist")
 ck(mobile.start_direct_exposure("office:wild62").get("ok",false) and mobile.save_case("user://witness-mobile.json"),"start and save at actual mobile coordinate")
 var mobile_reloaded=S.new()
 ck(mobile_reloaded.load_case("user://witness-mobile.json") and mobile_reloaded.direct_exposure_active(),"replay validates displaced—not authored—coordinate")
 print("DIRECT WITNESS STATE ",passed," passed / ",failed," failed")
 quit(1 if failed else 0)
func ck_load(s,name:String)->bool:
 var ok=s.load_case("user://"+name)
 ck(ok,"load genuinely earned campaign save "+name)
 return ok
