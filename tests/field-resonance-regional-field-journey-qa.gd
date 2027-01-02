extends SceneTree
const S=preload("res://scripts/State.gd")
const E=preload("res://scripts/HabitatEcology.gd")
const A=preload("res://scripts/SpecimenArchive.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func place(s,area:String):
 s.set_ecology_enabled(false);s.visit(area)
 var m=s.map_data()
 for y in range(1,int(m.height)-1):
  for x in range(1,int(m.width)-1):
   var p=Vector2i(x,y)
   if not s.valid_cell(p,m) or not s.point_at(p).is_empty() or not s.door_at(p).is_empty():continue
   s.g.x=x;s.g.y=y
   if s.habitat_candidates().size()>=5:return
func fresh(area:String):
 var s=S.new()
 if not s.load_case("user://188-relay.json"):printerr("missing fixture");quit(2)
 s.recover();place(s,area);return s
func locate(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id:return p
 return {}
func approach(s,id:String)->bool:
 for i in range(150):
  if s.nearby(id):return true
  var p=locate(s,id)
  if p.is_empty():return false
  var r=s.route(Vector2i(p.x,p.y))
  if r.get("steps",[]).is_empty():return false
  var d=r.steps[0]
  if not s.step(d.x,d.y) or s.g.battle!=null:return false
 return false
func walk_spawn(s,id:String)->Dictionary:
 s.set_ecology_enabled(true)
 var area=str(s.g.map);var h=s.active_habitat_profile(area)
 ck(h.entries.any(func(e):return e.species==id),"species admitted in "+area)
 # Seed only RNG before walking; never inject the spawn or observation.
 var chosen=0
 for seed in range(1,20000):
  var prior=E.fresh(seed);prior.regions[area]=E.region();prior.regions[area].steps=int(h.min_steps)-1
  var trial=E.step(prior,area,h,[Vector2i(2,3)],Vector2i.ZERO)
  if trial.regions[area].spawn!=null and trial.regions[area].spawn.species==id:chosen=seed;break
 ck(chosen>0,"deterministic native RNG seed found "+area)
 if chosen==0:return {}
 var start=s.position();var direction=Vector2i.ZERO
 for d in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
  var q=start+d
  if s.valid_cell(q,s.map_data()) and s.point_at(q).is_empty() and s.door_at(q).is_empty():direction=d;break
 ck(direction!=Vector2i.ZERO,"legal walking path")
 if direction==Vector2i.ZERO:return {}
 for i in range(int(h.min_steps)):
  if i==int(h.min_steps)-1:s.g.ecology.seed=chosen
  var d=direction if i%2==0 else -direction
  if not s.step(d.x,d.y):return {}
 var p=s.habitat_point()
 ck(not p.is_empty() and p.entity==id,"actual walking spawns "+id+" "+area)
 if p.is_empty():return p
 ck(s.valid_cell(Vector2i(p.x,p.y),s.map_data()) and Vector2i(p.x,p.y)!=s.position(),"spawn on real legal distinct cell")
 return p
func run():
 var s=fresh("broadcast_ridge")
 var p=walk_spawn(s,"AWE-081")
 if p.is_empty():quit(1);return
 ck(approach(s,p.id),"approach mobile Echolet via real steps")
 var d=s.field_phenomenon_details(p.id)
 ck(d.get("regional",false) and d.get("regional_new",false),"new local reading")
 var r=s.read_field_phenomenon(p.id)
 ck(r.get("ok",false) and s.g.ecology.regions.broadcast_ridge.observed.has("AWE-081"),"native local evidence filed")
 ck(s.g.research["AWE-081"].proof.field_observation and s.read_field_phenomenon(p.id).is_empty(),"duplicate reading cannot farm evidence")
 var result=s.interact(p.id)
 ck(result.kind=="battle" and s.g.battle.observed and s.g.battle.regional_tactics_revision==1,"actual encounter carries observation")
 ck(s.enemy_intent().get("kind","")=="settle" or s.enemy_intent().get("action","")=="settle","observed Echolet safe-opening forecast: "+str(s.enemy_intent()))
 result=s.action("move","Guard")
 ck(result.get("ok",false) and s.g.battle!=null,"safe opening actually executed")
 result=s.action("bind","Standard",0.0)
 ck(result.get("ok",false) and s.g.research["AWE-081"].bound,"ordinary Standard containment succeeds")
 s.set_ecology_enabled(false)
 var packet="research-packet-broadcast-fam-031"
 ck(approach(s,packet),"actual dossier packet reachable")
 result=s.recover_dossier_packet(packet,"user://195-echolet-dossier.json")
 ck(result.get("kind","")=="researchPacket" and s.g.dossierRecovered.has("AWE-081"),"recover genuine Echolet dossier")
 place(s,"relay_woods");s.recover()
 p=walk_spawn(s,"AWE-081")
 if p.is_empty():quit(1);return
 ck(approach(s,p.id),"reach second live Echolet")
 d=s.field_phenomenon_details(p.id)
 ck(d.get("regional_new",false) and s.g.research["AWE-081"].seen,"second local reading despite known entity")
 ck(s.save_case("user://195-echolet-second-before-observe.json"),"actual second habitat UI fixture")
 r=s.read_field_phenomenon(p.id)
 ck(r.get("ok",false) and r.profile.reading!=str(s.field_phenomena["AWE-081"].regional_readings.broadcast_ridge),"distinct memetic dimension evidence")
 ck(s.save_case("user://195-echolet-two-habitats.json"),"persist live second observation")
 var reload=S.new()
 ck(reload.load_case("user://195-echolet-two-habitats.json"),"reload actual regional reading")
 var add=A.study_addendum(reload,"AWE-081")
 ck(add.get("field",{}).get("regions",[]).size()==2,"registered research archive includes both actual locations")
 print("ARCHIVE ",add)
 place(reload,"broadcast_ridge")
 ck(approach(reload,"chapter2-compare"),"actual Lena follow-up reachable")
 var spoken=reload.chapter2_offer("chapter2-compare")
 ck("Echolet" in str(spoken.get("message","")) and "grove" in str(spoken.get("message","")),"Lena acknowledges the two genuinely retained field readings")
 var unobserved=fresh("broadcast_ridge")
 ck(approach(unobserved,"chapter2-compare"),"unobserved fixture Lena reachable")
 ck(not "Echolet" in str(unobserved.chapter2_offer("chapter2-compare").get("message","")),"no invented field history in unobserved path")

 for row in [["alder_habitat","wild-alder-umbrellit"],["alder_habitat","wild-alder-keyling"],["relay_woods","wild-memetic-pagelet"],["relay_assembly","wild-memetic-applause"]]:
  s=fresh(row[0]);s.set_ecology_enabled(true)
  p=locate(s,row[1])
  ck(not p.is_empty(),"authored resident present "+str(row))
  if p.is_empty():continue
  ck(approach(s,p.id),"approach authored moving resident "+p.id)
  d=s.field_phenomenon_details(p.id)
  ck(d.get("regional",false),"regional authored resident evidence "+p.id)
  r=s.read_field_phenomenon(p.id);ck(r.get("ok",false),"actual reading "+p.id)
  result=s.interact(p.id);ck(result.get("kind","")=="battle" and s.g.battle.observed,"local reading prepares authored resident encounter "+p.id)
  if s.g.battle!=null:
   result=s.action("bind","Standard",0.0)
   ck(result.get("ok",false) and s.g.research[p.entity].bound and locate(s,p.id).is_empty(),"bound authored resident disappears "+p.id)
   if p.entity=="AWE-067":
    s.set_ecology_enabled(false)
    ck(approach(s,"alder-habitat-log"),"Theo's actual orchard field log reachable")
    ck("Your Umbrellit reading" in str(s.alder_offer("alder-habitat-log").get("message","")),"real orchard file reacts to local observation")
    place(s,"alder_town");ck(approach(s,"alder-theo"),"Theo reachable after actual observation")
    ck("Your Umbrellit reading" in str(s.alder_offer("alder-theo").get("message","")),"Theo remembers observed local ecology")

 print("REGIONAL FIELD ",n," checks ",fail," failures");quit(1 if fail else 0)
