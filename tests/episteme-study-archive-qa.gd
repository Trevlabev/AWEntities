extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func _initialize():call_deferred("run")
func ck(ok:bool,desc:String):
 checks+=1
 if ok:print("PASS ",desc)
 else:fails+=1;push_error(desc)
func near(s,point:String)->bool:
 for p in s.field_points():
  if p.id!=point:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(point)
 return false
func look(s,id:String)->Dictionary:
 if not near(s,id):return {}
 return s.interact(id)
func door(s,to:String):
 for d in s.map_data().doors:
  if d.to!=to:continue
  var route=s.route(Vector2i(d.x,d.y))
  for step in route.steps:s.step(step.x,step.y)
  return
func lab(s):
 s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual intake")
 look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"actual elevator")
 look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"actual grounding")
 look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"actual debrief")
 door(s,"lab");ck(s.complete_lab_intro(),"actual lab intro")
func addendum(s,id:String)->Dictionary:return s.dossier_record(id).get("study",{})
func run():
 var s=State.new()
 ck(s.load_case("user://earned-broadcast-ridge.json"),"genuine older Broadcast Ridge record restores")
 if s.g.party.size()<4:quit(2);return
 var unchanged=s.g.duplicate(true)
 var first=addendum(s,"AWE-099")
 var pending=addendum(s,"AWE-100")
 var declared=s.data.interstice_experiments["AWE-099"]
 var later=s.data.interstice_experiments["AWE-100"]
 ck(first.get("interstice",{}).get("filed",false) and first.get("interstice",{}).get("finding","")==declared.response,"actual existing Antennit receipt supplies exact authored observation")
 ck(first.get("interstice",{}).get("specimens",[]).any(func(u):return u.id==s.g.party[2].specimen_id),"actual individual attributed to study")
 ck(first.get("field",{}).get("filed",false),"actual prior field observation appears separately")
 ck(not pending.get("interstice",{}).get("filed",false) and later.action==pending.get("interstice",{}).get("method","") and not JSON.stringify(pending).contains(later.response),"Relaygon's declared procedure visible but unearned result absent")
 ck(s.dossier_record("AWE-010").registered and not s.dossier_record("AWE-010").recovered and s.dossier_record("AWE-010").passages.is_empty() and addendum(s,"AWE-010").get("field",{}).get("filed",false),"registered before document displays own field receipt without magically recovering document")
 ck(s.dossier_record("AWE-129").registered and not addendum(s,"AWE-129").get("interstice",{}).get("owned",true) and addendum(s,"AWE-129").get("interstice",{}).get("method","").is_empty(),"Room Thirteen narrative registration does not fabricate an owned specimen or procedure")
 ck(s.dossier_record("AWE-147").is_empty() and addendum(s,"AWE-147").is_empty(),"unavailable record not exposed")
 ck(s.dossier_rows("studied").any(func(d):return d.id=="AWE-099") and not s.dossier_rows("studied").any(func(d):return d.id=="AWE-004"),"studied filter separates actual evidence from registration")
 ck(str(s.dossier_record("AWE-100").get("file_source","")).length()>0 and str(s.dossier_record("AWE-010").get("file_source","")).is_empty(),"recovered packet location only from known record")
 ck(s.g==unchanged,"all archive reads are side-effect free")
 var i=s.g.party.find_custom(func(u):return u.id=="AWE-100")
 ck(i>=0,"genuinely owned Relaygon")
 var sid=str(s.g.party[i].specimen_id)
 ck(s.project_to_interstice().ok,"native physical anchor and projection")
 ck(s.deposit_partner(i),"native deposit of Relaygon")
 ck(near(s,"interstice-autonomous"),"walk actual occupied containment zone")
 var receipt=s.interstice_experiment(sid,later.id)
 ck(receipt.get("ok",false),"native controlled experiment committed")
 var studied=addendum(s,"AWE-100")
 ck(studied.get("interstice",{}).get("filed",false) and studied.get("interstice",{}).get("finding","")==later.response,"completed study reveals only authored result")
 ck(studied.get("interstice",{}).get("specimens",[]).any(func(u):return u.id==sid),"specific registered specimen recorded")
 var before=s.g.duplicate(true)
 ck(not s.interstice_experiment(sid,later.id).ok and s.g==before,"no repeated research award")
 ck(s.save_case("user://episteme-study-filed.json"),"actual completed observation saves")
 var reload=State.new()
 ck(reload.load_case("user://episteme-study-filed.json") and addendum(reload,"AWE-100")==studied,"reload exact projection from existing native receipt, no extra durable system")
 var fresh=State.new();lab(fresh)
 ck(near(fresh,"research-packet-lab-fam-001") and fresh.interact("research-packet-lab-fam-001").kind=="researchPacket","real optional file recovered before binding")
 var restricted=fresh.dossier_record("AWE-001")
 ck(restricted.recovered and not restricted.registered and restricted.study.is_empty() and restricted.passages.any(func(p):return p.redacted),"unregistered report remains restricted without future study results")
 ck(not JSON.stringify(restricted).contains(fresh.data.interstice_experiments["AWE-001"].response),"unearned specimen response excluded from projection")
 ck(fresh.save_case("user://episteme-before-bound.json"),"real prebinding UI test record")
 var ritual=State.new();ck(ritual.load_case("user://pocket-complete.json"),"actual previously completed protective ritual record restores")
 var rit=addendum(ritual,"AWE-125")
 ck(rit.get("rituals",[]).any(func(row):return row.specimen==ritual.g.directExposure.resolved["thirteen:wild125"]),"actual direct ritual specimen receipt presented, no invented bond")
 print("EPISTEME STUDY ARCHIVE ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
