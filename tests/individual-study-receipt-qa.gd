extends SceneTree
const State=preload("res://scripts/State.gd")
const Archive=preload("res://scripts/SpecimenArchive.gd")
var checks=0
var failures=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func near(s,point:String)->bool:
 for p in s.field_points():
  if p.id!=point:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.nearby(point)
 return false
func run():
 var s=State.new()
 ck(s.load_case("user://right-of-return-full.json"),"actual previous earned case")
 var i=s.g.party.find_custom(func(u):return u.id=="AWE-007")
 ck(i>=0,"owned canonical partner")
 if i<0:quit(1);return
 var sid=str(s.g.party[i].specimen_id)
 var original=s.g.duplicate(true)
 var first=Archive.individual_receipt(s,sid)
 ck(first.studies.is_empty() and not first.pending.is_empty() and not first.reserve,"no invented study; exact current action available")
 ck(Archive.individual_receipt(s,"ICS-unavailable").is_empty() and s.g==original,"read-only and no unknown individual")
 ck(s.project_to_interstice().ok,"actual native projection")
 ck(s.deposit_partner(i),"native deposit")
 ck(near(s,"interstice-autonomous"),"reach real habitat")
 var trial=s.Interstice.experiment(s.data,"AWE-007")
 var r=s.interstice_experiment(sid,trial.id)
 ck(r.get("ok",false),"actual individual experiment complete")
 var after=Archive.individual_receipt(s,sid)
 ck(after.reserve and after.studies.size()==1 and after.studies[0].finding==trial.response and after.pending.is_empty(),"projects exact individual study only after commit")
 var unchanged=s.g.duplicate(true)
 ck(not s.interstice_experiment(sid,trial.id).get("ok",false) and s.g==unchanged,"repeat cannot award another study")
 ck(s.save_case("user://integritas-study-receipt.json"),"persist actual receipt source")
 var re=State.new();ck(re.load_case("user://integritas-study-receipt.json") and Archive.individual_receipt(re,sid)==after,"round trip exact receipt")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=re;a.start_case();a.reduced_scene_motion=true;await process_frame
 a.show_partner_details(after.index,true);await process_frame
 var b=a.layer.get_node_or_null("IndividualStudy")
 ck(b!=null,"actual roster individual study button")
 if b==null:quit(1);return
 b.pressed.emit();await process_frame
 ck(a.layer.name=="IndividualStudyReceipt","native button opens individual evidence screen")
 var labels=a.layer.find_children("*","Label",true,false).map(func(l):return l.text)
 ck(labels.any(func(t):return t.contains(sid) and t.contains(trial.response)),"player sees exact committed response and specimen ID")
 var back=a.layer.find_children("*","Button",true,false).filter(func(btn):return btn.text=="PARTNER")[0]
 back.pressed.emit();await process_frame
 ck(a.layer.name=="PartnerProfile","returns to same individual")
 for player in a.find_children("*","AudioStreamPlayer",true,false):player.stop()
 a.queue_free();await process_frame;await process_frame
 print("INDIVIDUAL STUDY RECEIPT ",checks," checks / ",failures," failures");quit(int(failures>0))
