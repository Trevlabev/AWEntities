extends SceneTree
const State=preload("res://scripts/State.gd")
const Ecology=preload("res://scripts/HabitatEcology.gd")
const Progression=preload("res://scripts/EntityProgression.gd")
var checks=0
var failures=0
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
 return v
func _initialize():call_deferred("run")
func save(s,tag:String):
 var path=OS.get_environment("OUT")+"/"+tag+".json"
 ck(s.save_case(path),"save "+tag)
 var test=State.new();ck(test.load_case(path),"verified restore "+tag)
func go(s,at:Vector2i)->bool:
 var q=s.route(at)
 if q.is_empty():return false
 for d in q.steps:
  if not s.step(d.x,d.y):return false
 return true
func spawn(s,id:String)->bool:
 var profile=s.active_habitat_profile(s.g.map)
 var region=Ecology.region();region.steps=profile.min_steps-1
 var prior=s.g.ecology.duplicate(true);prior.enabled=true
 prior.regions[s.g.map]=region
 var cells=s.habitat_candidates()
 for attempt in range(1,1500):
  prior.seed=attempt
  var result=Ecology.step(prior,s.g.map,profile,cells,s.position())
  var selected=result.regions[s.g.map].spawn
  if selected!=null and selected.species==id:
   s.g.ecology=prior;s.advance_ecology()
   return s.habitat_point().get("entity","")==id
 return false
func approach(s,id:String,tag:String)->bool:
 for t in range(90):
  if s.g.battle!=null:return s.g.battle.enemy.id==id
  var p=s.habitat_point()
  if p.is_empty():return false
  var at=Vector2i(p.x,p.y)
  if abs(at.x-s.position().x)+abs(at.y-s.position().y)<=1:
   save(s,tag+"-field")
   var reading=s.read_field_phenomenon(str(p.id));ck(reading.get("ok",false),"observe "+id)
   return s.interact(str(p.id)).get("kind","")=="battle"
  var q=s.route(at)
  if q.is_empty() or q.steps.is_empty():return false
  var d=q.steps[0]
  if not s.step(d.x,d.y):return false
 return false
func run():
 var base=OS.get_environment("FIXTURES")
 print("VERSION ",ProjectSettings.get_setting("application/config/version"))
 ck(ProjectSettings.get_setting("application/config/version")=="0.60.0-alpha","aligned real project version")
 for row in [["AWE-019","AWE-021",["Scan Field","Disrupt"],"silent-boundary-study","echo-sink-study",["Hush Field","Echo Sink","Null Chorus"]],["AWE-034","AWE-036",["Observe","Reconcile","Guard"],"closed-bud-study","reverie-thread-study",["Drowsing Pollen","Reverie Thread","Lucid Bloom"]]]:
  var id=row[0];var final=row[1];var s=State.new()
  if not ck(s.load_case(base+"/stillness-"+id+".json"),"restore actual earlier earned fixture "+id):continue
  if not ck(s.return_from_interstice().ok,"return to original physical region"):continue
  s.recover()
  if not ck(spawn(s,id),"seeded actual habitat "+id):continue
  if not ck(approach(s,id,id),"real approach and contact"):continue
  save(s,id+"-prebind")
  for move in row[2]:ck(s.action("move",move).get("ok",false),"native prebind move "+move)
  if not ck(s.g.battle!=null and s.bind_chance("Standard")==1.0,"valid guaranteed protocol"):continue
  var b=s.action("bind","Standard",.99)
  if not ck(b.get("bound",false),"new specimen bound"):continue
  var sid=b.bound_specimen_id;var index=s.g.party.find_custom(func(u):return u.specimen_id==sid)
  var u=s.g.party[index];u.merge(Progression.award(s.data,u,1000).unit,true)
  ck(s.project_to_interstice().ok,"projection")
  ck(s.deposit_partner(index),"deposit")
  var p=s.map_data().points.filter(func(v):return v.id=="interstice-autonomous")[0];ck(go(s,Vector2i(p.x,p.y)),"actual walk to habitat")
  ck(s.interstice_experiment(sid,row[3]).ok,"first specimen evidence")
  var ri=s.interstice_reserve_index(sid);ck(s.manifestation_details(ri,true).ready,"first manifestation ready");save(s,id+"-morph1-ready")
  ck(s.manifest_partner(ri,true).ok,"first morph")
  ck(s.interstice_experiment(sid,row[4]).ok,"second specimen evidence")
  ck(s.manifestation_details(ri,true).ready,"second manifestation ready");save(s,id+"-morph2-ready")
  # Independently restore original earned final form. Bring it into lead slot,
  # return through anchored projection, encounter native species again.
  s=State.new();ck(s.load_case(base+"/stillness-"+id+".json"),"restore original learned final")
  ck(s.exchange_partner(0,0),"exchange earned final into party")
  ck(s.g.party[0].id==final,"correct final lead")
  ck(s.return_from_interstice().ok,"return")
  s.recover()
  ck(spawn(s,id),"second encounter seeded through actual ecology")
  ck(approach(s,id,id+"-final"),"final form actual contact")
  save(s,id+"-combat")
  # Each signature on separately restored same valid battle, to measure PP,
  # actual combat outcome and correct resource/attack effect.
  for name in row[5]:
   var x=State.new();assert(x.load_case(OS.get_environment("OUT")+"/"+id+"-combat.json"))
   var detail=x.move_details(name);print("DETAIL ",name," ",detail)
   var before=x.g.party[0].pp.get(name,detail.get("pp",0))
   var hp=int(x.g.battle.enemy.hp)
   var result=x.action("move",name)
   var after=x.g.party[0].pp.get(name,0)
   ck(result.get("ok",false) and int(after)==int(before)-1,"canonical PP "+name+" "+str(before)+"->"+str(after))
   print("MOVE ",name," enemy before ",hp," result ",result)
 print("VISUAL FIXTURE CHECKS ",checks," FAILURES ",failures);quit(failures)
