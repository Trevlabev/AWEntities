extends SceneTree
const State=preload("res://scripts/State.gd")
const Ecology=preload("res://scripts/HabitatEcology.gd")
const Progression=preload("res://scripts/EntityProgression.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,at:Vector2i)->bool:
 var r=s.route(at)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func spawn(s,id:String)->bool:
 # Controlled seed search against actual regional policy: no forced spawn record.
 var profile=s.active_habitat_profile(s.g.map)
 var region=Ecology.region();region.steps=profile.min_steps-1
 var before=s.g.ecology.duplicate(true);before.enabled=true
 before.regions[s.g.map]=region
 var cells=s.habitat_candidates()
 for attempt in range(1,800):
  before.seed=attempt
  var result=Ecology.step(before,s.g.map,profile,cells,s.position())
  var selected=result.regions[s.g.map].spawn
  if selected!=null and selected.species==id:
   s.g.ecology=before
   # Actual authoritative ecology tick at valid physical position.
   s.advance_ecology()
   return s.habitat_point().get("entity","")==id
 return false
func approach(s)->bool:
 for t in range(90):
  if s.g.battle!=null:return true
  var p=s.habitat_point()
  if p.is_empty():return false
  var pt=Vector2i(p.x,p.y)
  if abs(pt.x-s.position().x)+abs(pt.y-s.position().y)<=1:
   var reading=s.read_field_phenomenon(str(p.id))
   ck(reading.get("ok",false),"field observation "+str(p.entity))
   return s.interact(str(p.id)).get("kind","")=="battle"
  var route=s.route(pt)
  if route.is_empty() or route.steps.is_empty():return false
  var step=route.steps[0]
  if not s.step(step.x,step.y):return false
 return false
func run():
 var base=OS.get_environment("FIXTURES")
 var s=State.new()
 for id in ["AWE-019","AWE-020","AWE-021","AWE-034","AWE-035","AWE-036"]:
  for side in ["front","back","icon"]:
   var tex=load("res://assets/sprites/"+id+"-"+side+".png")
   ck(tex is Texture2D and tex.get_width()==(96 if side=="icon" else 512),id+" "+side+" loaded")
  for side in ["front","back"]:
   var tex=load("res://assets/sprites/action/"+id+"-"+side+"-action.png")
   ck(tex is Texture2D and tex.get_width()==512,id+" "+side+" action loaded")
  ck(s.data.moves.has(Progression.signature(s.data,id)) and not Progression.family(s.data,id).is_empty(),id+" signature and family realized")
 for test in [["AWE-034","qa-coherence-survey.json",["clearing"],["Observe","Reconcile","Guard"],"closed-bud-study","reverie-thread-study"],["AWE-019","chapter-before-thirteen.json",["service"],["Scan Field","Disrupt"],"silent-boundary-study","echo-sink-study"]]:
  s=State.new()
  if not s.load_case(base+"/"+test[1]):ck(false,"restore prior fixture "+test[1]);continue
  s.set_ecology_enabled(false)
  for destination in test[2]:
   ck(door(s,destination),"actual doorway "+destination)
  s.recover()
  if not spawn(s,test[0]):ck(false,"seeded actual ecology spawn "+test[0]);continue
  ck(s.habitat_point().entity==test[0],"new species in valid habitat")
  if not approach(s):ck(false,"contact "+test[0]);continue
  ck(s.g.battle.enemy.id==test[0],"encounter correct species")
  ck(s.bind_chance("Standard")<1.0,"unprepared not guaranteed")
  for move in test[3]:
   if s.g.battle==null:break
   ck(s.action("move",move).get("ok",false),"native procedure "+move)
  if s.g.battle==null:ck(false,"encounter terminated before binding");continue
  ck(s.bind_chance("Standard")==1.0,"completed protocol guarantees Standard")
  var b=s.action("bind","Standard",.99)
  if not b.get("bound",false):ck(false,"actual successful binding");continue
  ck(b.bound and s.habitat_point().is_empty(),"bind once, consumed roaming entity")
  var sid=b.bound_specimen_id;var index=s.g.party.find_custom(func(u):return u.specimen_id==sid)
  ck(index>=0,"bound specimen in party")
  # XP qualification: use the canonical award calculation to reach the level
  # threshold in controlled QA, then actually file individual experiments.
  var unit=s.g.party[index];var old_id=unit.specimen_id
  unit.merge(Progression.award(s.data,unit,1000).unit,true)
  ck(not s.manifestation_details(index).ready,"individual evidence required despite level")
  ck(s.project_to_interstice().ok,"return to actual Interstice")
  ck(s.deposit_partner(index),"deposit new specimen")
  var p=s.map_data().points.filter(func(v):return v.id=="interstice-autonomous")[0]
  ck(go(s,Vector2i(p.x,p.y)),"walk to autonomous habitat")
  var e=s.interstice_experiment(sid,test[4]);ck(e.ok,"individual experiment accepted")
  var ri=s.interstice_reserve_index(sid)
  ck(s.manifestation_details(ri,true).ready,"first morph qualifies")
  var morph=s.manifest_partner(ri,true);ck(morph.ok and s.g.reserve[ri].specimen_id==old_id,"actual first morph retains identity")
  ck(not s.manifestation_details(ri,true).ready,"second morph separately gated")
  ck(s.interstice_experiment(sid,test[5]).ok,"second individual experiment")
  ck(s.manifestation_details(ri,true).ready,"final morph unlocked")
  var final=s.manifest_partner(ri,true);ck(final.ok and s.g.reserve[ri].specimen_id==old_id,"actual final morph retains identity")
  ck(s.save_case("user://stillness-"+test[0]+".json"),"save final morph")
  var restored=State.new();ck(restored.load_case("user://stillness-"+test[0]+".json"),"reload final morph and research")
 print("STILLNESS CHECKS ",checks," FAILURES ",failures)
 quit(failures)
