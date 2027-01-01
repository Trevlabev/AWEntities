extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
const SLOT="user://161-connected-slice.json"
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
 ck(event.get("id")=="INT-10" and s.g.interference.committed.has("INT-10"),"actual post-credit reality incident committed")
 var witnessed=State.Interference.pages(s,event)
 ck(witnessed.any(func(p):return p.role=="rao" and p.text.contains("county teams")),"mandatory Meridian independent pressure")
 ck(witnessed.any(func(p):return p.get("crisis_sequence","")=="primordial_hint"),"existing primordial reveal preserved")
 ck(s.interference_acknowledge("INT-10",SLOT),"post-credit witness acknowledged")
 var opening=s.start_next_chapter("ordinary",SLOT)
 ck(opening.ok and spoken(opening,"june","breakfast") and spoken(opening,"vale","signed transfer"),"June sets personal boundary; Vale directs actual next evidence")
 for r in State.OrdinaryHours.RECORDS:
  act(s,"ordinary","ordinary-"+r,"inspect")
  act(s,"ordinary","ordinary-"+r,State.OrdinaryHours.CLASSIFICATION[r])
 for pair in [["ordinary-lab","control"],["ordinary-employee","consent"],["ordinary-marker","marker"],["ordinary-panel","test"],["ordinary-employee","separate_badge"],["ordinary-manifestation","observe"],["ordinary-manifestation","separate"]]:
  if not act(s,"ordinary",pair[0],pair[1]).get("ok",false):quit(1);return
 var close=act(s,"ordinary","ordinary-personnel","close")
 ck(spoken(close,"rao","Alder Basin") and s.g.ordinaryHours.phase=="closed","mandatory Meridian stakes and Alder trigger only after resolution")
 var before_alder=s.g.duplicate(true)
 var alder=s.start_next_chapter("alder",SLOT)
 ck(alder.ok and s.g.map=="alder_square" and spoken(alder,"rhea","breakfast") and spoken(alder,"theo","delivery maps"),"real Alder arrival linked emotionally and concretely to Ordinary Hours")
 for pair in [["alder-square-report","region_record"],["alder-square-theo","region_commit"]]:
  if not act(s,"alder",pair[0],pair[1]).get("ok",false):quit(1);return
 ck(door(s,"alder_town"),"real path to town")
 act(s,"alder","alder-resident","consent")
 for id in ["alder-receipt","alder-current-address","alder-old-address"]:act(s,"alder",id,"record")
 var compare=act(s,"alder","alder-theo","compare")
 ck(spoken(compare,"rao","engineer") and spoken(compare,"elsie","house"),"mandatory disagreement tied to resident and real parcel")
 ck(door(s,"alder_trail"),"real path to trail")
 for id in ["alder-trail-a","alder-trail-b"]:act(s,"alder",id,"region_record")
 act(s,"alder","alder-trail-test","region_commit");ck(door(s,"alder_habitat"),"real orchard route after survey")
 for pair in [["alder-marker","marker"],["alder-guardian","observe"],["alder-rhea","challenge"],["alder-guardian","relocate"]]:act(s,"alder",pair[0],pair[1])
 ck(door(s,"alder_town"),"return to Elsie")
 var alder_close=act(s,"alder","alder-resident","return")
 ck(alder_close.ok and spoken(alder_close,"lena","tomorrow") and spoken(alder_close,"officer","stable marker"),"human payoff and direct witnessed follow-on")
 var dead=s.start_next_chapter("dead_air",SLOT)
 ck(dead.ok and s.g.map=="broadcast_ridge" and spoken(dead,"rhea","return record") and spoken(dead,"lena","original"),"chapter II arrival explicitly links June and the independently sourced warning")
 for pair in [["chapter2-lena","consent"],["chapter2-programme","record"],["chapter2-maintenance","record"],["chapter2-copy","record"],["chapter2-compare","conditional"],["chapter2-marker","marker"]]:act(s,"dead",pair[0],pair[1])
 ck(door(s,"broadcast_station"),"native station path")
 for pair in [["chapter2-isolate","isolate"],["chapter2-check","check"],["chapter2-tone","tone"],["chapter2-refrain","reconcile"]]:act(s,"dead",pair[0],pair[1])
 var close_dead=act(s,"dead","chapter2-custody","sealed")
 ck(spoken(close_dead,"rao","missing-person") and spoken(close_dead,"lena","my decision") and not s.g.observations.has("vestigia-meridian-ridge-label"),"mandatory human custody dispute even without optional kit receipt")
 var relay=s.start_next_chapter("relay",SLOT)
 ck(relay.ok and spoken(relay,"rhea","That's on us") and s.g.deadAirChapter.relay.phase=="accepted","clear consequence and follow-up in actual native case")
 ck(door(s,"switchback_village"),"actual village entry")
 for pair in [["chapter2-relay-lena","relay_consent"],["chapter2-relay-flood_log","relay_record"],["chapter2-relay-rain_gauge","relay_record"],["chapter2-relay-retained_phrase","relay_record"],["chapter2-relay-compare","relay_conditional"]]:act(s,"dead",pair[0],pair[1])
 for row in State.DeadAirChapter.Domain.content().stages:
  if not ck(door(s,row.map),"actual Memetic path "+row.map):quit(1);return
  for i in [0,1]:act(s,"dead",row.points[i],"memetic_read")
  if row.id=="studio":
   act(s,"dead",row.points[2],"memetic_speak_dark");act(s,"dead",row.points[1],"memetic_verify_transcript")
  elif row.id=="archive":
   for i in [0,1]:act(s,"dead",row.points[i],"memetic_seal_tape")
  elif row.id=="chamber":
   for i in [0,1]:act(s,"dead",row.points[i],"memetic_isolate_receiver")
  var solved=act(s,"dead",row.points[2],"memetic_commit")
  if row.id=="assembly":ck(spoken(solved,"rhea","June"),"actual optionality theme connects Rhea's conduct to June")
  if row.id=="interior":ck(spoken(solved,"vale","next choice"),"actual contradiction pays off the earlier warning")
 ck(door(s,"relay_gorge"),"physical approach to boss locus")
 ck(s.save_case("user://161-earned-locus.json"),"full connected path earned boss-locus fixture")
 var entry=act(s,"dead","chapter2-relay-morrowcall","relay_battle")
 ck(entry.ok and s.g.battle.kind=="morrowcall","real boss battle admitted after all physical trials")
 var r=State.new();ck(r.load_case(SLOT) and r.g.battle.kind=="morrowcall" and r.g.ordinaryHours.phase=="closed","combined continuous journey reloads")
 print("CONNECTED SLICE ",checks-fails,"/",checks);quit(int(fails>0))
