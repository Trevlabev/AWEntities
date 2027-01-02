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
 if not str(r.get("manifestation","")).is_empty():ck(s.interference_acknowledge(str(r.manifestation),path),"acknowledge actual witness before proceeding")
 return r.get("ok",false)
func prepare(s,path:String,order:Array)->bool:
 if not action(s,"alder-assignment","accept",path):return false
 ck(s.g.ordinaryHours.phase=="idle","optional Ordinary Hours does not block chapter")
 if not action(s,"alder-assignment","depart",path):return false
 ck(s.g.map=="alder_square" and s.g.alderBasin.phase=="investigating","ordinary departure enters inhabited village center")
 if not action(s,"alder-square-report","region_record",path):return false
 # Read both optional sources in reverse order; the player can discover
 # these before meeting Theo and without any compulsory progression.
 if not action(s,"alder-delivery-ledger","delivery_read",path):return false
 if not action(s,"alder-delivery-postmark","delivery_read",path):return false
 if not action(s,"alder-postmaster","delivery_compare",path):return false
 ck(not s.institutional_record("alder-delivery-compared").is_empty(),"genuine optional witness comparison before chapter progression")
 var r=s.g.duplicate(true)
 for i in range(15):s.patrol_staff_idle(i)
 ck(s.g==r,"patrol cannot alter current campaign or optional records")
 if not action(s,"alder-square-theo","region_commit",path):return false
 ck(door(s,"alder_town"),"native neighborhood route after county report")
 ck(not s.flag("alderHabitatOpen"),"orchard gate requires evidence and consultation")
 if not go(s,"alder-theo"):return false
 var snapshot=s.g.duplicate(true)
 ck(not s.alder_action("alder-theo","compare",path).get("ok",false) and s.g==snapshot,"cannot infer origin before three records")
 if not action(s,"alder-resident","consent",path):return false
 for id in order:
  if not action(s,id,"record",path):return false
 if not go(s,"alder-theo"):return false
 var compare=s.alder_action("alder-theo","compare",path)
 ck(compare.get("ok",false),"actual mandatory Theo comparison")
 ck(compare.get("pages",[]).any(func(p):return "Nell kept the postmark" in str(p.text)),"mandatory confrontation recalls actual optional discovery, not assumed")
 if not compare.get("ok",false):return false
 if not str(compare.get("manifestation","")).is_empty():ck(s.interference_acknowledge(str(compare.manifestation),path),"acknowledge actual witness before proceeding")
 ck(s.flag("alderHabitatOpen"),"record comparison opens ecological route")
 ck(door(s,"alder_trail"),"actual woodland trail from town")
 for id in ["alder-trail-a","alder-trail-b"]:
  if not action(s,id,"region_record",path):return false
 if not action(s,"alder-trail-test","region_commit",path):return false
 ck(door(s,"alder_habitat"),"native physical route to orchard")
 ck(go(s,"alder-guardian"),"guardian physically reachable")
 ck(not s.alder_action("alder-guardian","relocate",path).get("ok",false),"no displacement before independent marker")
 if not action(s,"alder-marker","marker",path):return false
 ck(s.save_case("user://expanded-witness-before.json"),"earned pre-observation fixture")
 if not action(s,"alder-guardian","observe",path):return false
 if not action(s,"alder-rhea","challenge",path):return false
 ck(s.g.alderBasin.response and s.g.alderBasin.rhea,"Rhea's response grounded in observation")
 ck(s.save_case("user://expanded-guardian-ready.json"),"earned guardian decision fixture")
 return true

func chapter(s,id:String,a:String,path:String)->bool:
 if not go(s,id):ck(false,"reachable "+id);return false
 var q=s.chapter2_action(id,a,path);ck(q.ok,"native "+id+" / "+a)
 if id=="chapter2-lena" and a=="consent":ck(q.get("pages",[]).any(func(p):return "Remember the carrier" in str(p.text)),"DEAD AIR Lena recalls delivered optional evidence")
 return q.ok
func run():
 for starter in ["AWE-004"]:
  var s=State.new();var path="user://expanded-"+starter+".json"
  if not s.load_case("user://episode-zero-qualified-"+starter+".json"):ck(false,"earned Episode Zero "+starter);continue
  s.set_ecology_enabled(false)
  if s.g.map!="operations" and not door(s,"operations"):ck(false,"operations reachable");continue
  var event=s.interference_postcredits(path)
  if event.get("id","")=="INT-10":ck(s.interference_acknowledge("INT-10",path),"crisis witnessed "+starter)
  if not prepare(s,path,["alder-receipt","alder-current-address","alder-old-address"]):continue
  if not action(s,"alder-guardian","relocate",path) or not door(s,"alder_town") or not action(s,"alder-resident","return",path) or not door(s,"operations"):ck(false,"Alder completed and physically returned");continue
  ck(s.g.alderBasin.phase=="closed","Alder resolved "+starter)
  var ok=true
  for pair in [["chapter2-assignment","accept"],["chapter2-assignment","depart"],["chapter2-lena","consent"],["chapter2-programme","record"],["chapter2-maintenance","record"],["chapter2-copy","record"],["chapter2-compare","conditional"],["chapter2-marker","marker"]]:
   if not chapter(s,pair[0],pair[1],path):ok=false;break
  if not ok or not door(s,"broadcast_station"):ck(false,"broadcast station reached");continue
  for pair in [["chapter2-isolate","isolate"],["chapter2-check","check"],["chapter2-tone","tone"],["chapter2-refrain","reconcile"],["chapter2-custody","anonymized"]]:
   if not chapter(s,pair[0],pair[1],path):ok=false;break
  if not ok or not door(s,"broadcast_ridge") or not chapter(s,"chapter2-return","return",path):ck(false,"Dead Air report accepted");continue
  if not chapter(s,"chapter2-assignment","relay_accept",path) or not chapter(s,"chapter2-assignment","depart",path) or not door(s,"switchback_village"):ck(false,"Relay 06 opened");continue
  for pair in [["chapter2-relay-lena","relay_consent"],["chapter2-relay-flood_log","relay_record"],["chapter2-relay-rain_gauge","relay_record"],["chapter2-relay-retained_phrase","relay_record"],["chapter2-relay-compare","relay_conditional"]]:
   if not chapter(s,pair[0],pair[1],path):ok=false;break
  if not ok:continue
  for row in State.DeadAirChapter.Domain.content().stages:
   if not door(s,row.map):ck(false,"physical door "+row.map);ok=false;break
   if starter=="AWE-001":ck(s.save_case("user://195-"+row.id+"-before.json"),"earned "+row.id+" entry fixture")
   var sequence=[[0,"memetic_read"],[1,"memetic_read"]]
   if row.id=="studio":sequence.append_array([[2,"memetic_speak_dark"],[1,"memetic_verify_transcript"]])
   elif row.id=="archive":sequence.append_array([[0,"memetic_seal_tape"],[1,"memetic_seal_tape"]])
   elif row.id=="chamber":sequence.append_array([[0,"memetic_isolate_receiver"],[1,"memetic_isolate_receiver"]])
   sequence.append([2,"memetic_commit"])
   for pair in sequence:
    if not chapter(s,row.points[pair[0]],pair[1],path):ok=false;break
   if not ok:break
   if starter=="AWE-001":ck(s.save_case("user://195-"+row.id+"-after.json"),"earned "+row.id+" settled fixture")
  if not ok or not door(s,"relay_gorge"):ck(false,"native Memetic route completed");continue
  ck(s.save_case("user://expanded-locus-"+starter+".json"),"all expanded chapter state saved "+starter)
  ck(chapter(s,"chapter2-relay-morrowcall","relay_battle",path) and s.g.battle.kind=="morrowcall","Morrowcall approach "+starter)
  var restored=State.new();ck(restored.load_case(path) and restored.g.battle.kind=="morrowcall","boss admitted after save/reload "+starter)
 print("EXPANDED ALL STARTERS ",checks-failures,"/",checks);quit(int(failures>0))
