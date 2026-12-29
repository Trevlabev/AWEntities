extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
const P="user://coherence-native-test.json"
func ck(value:bool,message:String):
 checks+=1
 if not value:fails+=1;push_error("FAIL "+message)
 else:print("PASS "+message)
func _initialize():call_deferred("run")
func site(s,map_id,point)->bool:
 s.visit(map_id)
 for p in s.field_points():
  if p.id!=point:continue
  for d in [Vector2i(0,1),Vector2i(1,0),Vector2i(0,-1),Vector2i(-1,0)]:
   var pos=Vector2i(p.x,p.y)+d
   if s.valid_cell(pos,s.map_data()) and s.point_at(pos).is_empty() and s.door_at(pos).is_empty():
    s.g.x=pos.x;s.g.y=pos.y;s.g.dir="up" if d.y==1 else "down" if d.y==-1 else "left" if d.x==1 else "right"
    return s.nearby(point)
 return false
func only_ledger(s,before)->bool:
 var now=s.g.duplicate(true);now.erase("coherence");return now==before
func snapshot(s)->Dictionary:
 var old=s.g.duplicate(true);old.erase("coherence");return old
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var s=State.new()
 ck(s.coherence.puzzles.size()==8 and s.coherence.sites.size()==8 and s.coherence.cases.size()==6 and s.coherence.relationships.species.size()==20,"all supplemental authored definitions loaded")
 ck(s.load_case("user://right-of-return-full.json"),"actual continuous full-campaign fixture")
 ck(s.g.coherence==State.CoherenceLedger.empty(),"previous save receives empty optional history only")
 ck(not s.coherence_file_puzzle("coh-par-clock","story-punchclock",[0,1,2],P),"remote filing rejected")
 ck(site(s,"reception","story-punchclock"),"near native study for transaction failure")
 var pristine=s.g.coherence.duplicate(true)
 ck(not s.coherence_file_puzzle("coh-par-clock","story-punchclock",[0,1,2],"user://absent-dir/record.json") and s.g.coherence==pristine,"failed file write rolls back history")
 ck(not s.coherence_file_puzzle("coh-par-clock","story-punchclock",[0,1,2,3],P),"no invented trailing actions after solution")
 for def in s.coherence.puzzles:
  if def.id=="coh-par-index":continue # annex-specific admission tested by separate path
  ck(site(s,def.map,def.point),"near actual supplemental point "+def.id)
  if def.id=="coh-par-path":s.interact(def.point)
  var before=snapshot(s)
  ck(s.coherence_offers(def.point).any(func(r):return r.id==def.id),"eligible recorded observation "+def.id)
  ck(not s.coherence_file_puzzle(def.id,def.point,[-1],P),"reject invalid action "+def.id)
  ck(s.coherence_file_puzzle(def.id,def.point,def.solution,P),"actual replay/file/save "+def.id)
  ck(only_ledger(s,before),"no gameplay mutation "+def.id)
  ck(not s.coherence_file_puzzle(def.id,def.point,def.solution,P),"duplicate denied "+def.id)
  var restored=State.new();ck(restored.load_case(P) and restored.g.coherence==s.g.coherence,"restore finding "+def.id)
 for c in s.coherence.cases:
  for step in c.steps:
   ck(site(s,step.map,step.point),"near actual speaker "+c.id)
   var before=snapshot(s)
   ck(not s.coherence_conversation(c.id,step.point).is_empty(),"actual conversation step "+c.id)
   ck(s.coherence_choose(c.id,step.point,"invalid",P).is_empty(),"invalid choice rejected")
   var r=s.coherence_choose(c.id,step.point,step.options[0].id,P)
   ck(r.get("ok",false) and r.get("reply","")==step.options[0].reply,"choice recorded and actual response "+c.id)
   ck(only_ledger(s,before),"choice has no durable campaign consequences beyond history")
 # Give a test fixture a conscious known entity to exercise each capability.
 for def in s.coherence.sites:
  if def.id=="coh-survey-07":continue
  ck(site(s,def.map,def.point),"actual survey site "+def.id)
  if not s.coherence_site_observed(s.g,def.point):
   ck(not s.coherence_offers(def.point).any(func(r):return r.id==def.id) and not s.coherence_file_survey(def.id,def.point,0,P),"survey cannot precede native inspection "+def.id)
  s.interact(def.point)
  var candidates=[]
  for species in s.data.entities:
   if s.data.entities[species].affinities.any(func(a):return def.affinities.has(a)) and not s.data.entities[species].name.is_empty():candidates.append(species)
  # First use an actual conscious party member if eligible; otherwise add a controlled fixture specimen.
  var eligible=State.CoherenceLedger.Capability.eligible(def,s.g.party,s.data.entities)
  if eligible.is_empty():
   var u=s.owned_unit(candidates[0]);s.g.party.append(u);s.learn(u.id,1,true)
   eligible=State.CoherenceLedger.Capability.eligible(def,s.g.party,s.data.entities)
  var before=snapshot(s)
  ck(not eligible.is_empty() and s.coherence_file_survey(def.id,def.point,eligible[0].index,P),"actual survey filed "+def.id)
  ck(only_ledger(s,before),"survey does not modify terrain or award progression")
  ck(not s.coherence_file_survey(def.id,def.point,eligible[0].index,P),"duplicate rejected "+def.id)
  if s.g.party.size()>2:s.g.reserve.append(s.g.party.pop_back())
 # Annex: actual threshold scanner, door, inscription and three positional seals.
 s.recover();s.set_ecology_enabled(false)
 ck(site(s,"archive","annexScanner"),"actual annex entrance")
 s.interact("annexScanner");ck(s.flag("annexAccess"),"existing threshold admission")
 var door=s.map_data().doors.filter(func(d):return d.to=="annex")[0]
 ck(go(s,Vector2i(door.x,door.y)) and s.g.map=="annex","actual annex doorway")
 ck(site(s,"annex","annexInscription"),"near native inscription")
 s.interact("annexInscription")
 for p in s.data.annexPlates:ck(go(s,Vector2i(p.x,p.y)),"actual seal walk "+p.label)
 ck(s.flag("annexSolved"),"native seal puzzle solved before supplemental study")
 ck(site(s,"annex","annexRecord"),"actual appendix study point")
 var before_annex=snapshot(s)
 ck(s.coherence_file_puzzle("coh-par-index","annexRecord",[0,2],P),"eighth puzzle files")
 ck(only_ledger(s,before_annex),"supplemental index cannot alter native annex state")
 ck(site(s,"annex","story-quality-unclaimed-object"),"eighth survey point")
 s.interact("story-quality-unclaimed-object")
 var site_def=s.coherence.sites.filter(func(r):return r.id=="coh-survey-07")[0]
 var elig=State.CoherenceLedger.Capability.eligible(site_def,s.g.party,s.data.entities)
 ck(not elig.is_empty() and s.coherence_file_survey(site_def.id,site_def.point,elig[0].index,P),"eighth survey files")
 # Controlled QA-owned roster: native stable specimen assigner, not a released cheat path.
 for species in s.coherence.relationships.species:
  var unit=s.owned_unit(species);s.g.reserve.append(unit);s.learn(species,1,true)
 ck(s.projection_available(),"projection admitted from existing annex cell")
 ck(s.project_to_interstice().ok,"actual projection committed")
 for u in s.g.reserve.duplicate():
  if not s.coherence.relationships.species.has(u.id):continue
  var zone=State.Interstice.zone(s.data,u.id)
  ck(site(s,"interstice",State.Interstice.ZONES[zone].point),"near own habitat "+u.id)
  var before=snapshot(s);var a=s.coherence.relationships.species[u.id].likes[0]
  var result=s.coherence_specimen_interact(zone,u.specimen_id,a,P)
  ck(result.get("accepted",false) and result.novel,"individual preference "+u.id+" / "+u.specimen_id)
  ck(only_ledger(s,before),"no native bond, damage or research mutation")
  ck(not s.coherence_specimen_interact(zone,u.specimen_id,a,P).get("novel",true),"repeat interaction does not inflate score")
 for row in s.coherence.relationships.pairs:
  var a=s.g.reserve.filter(func(u):return u.id==row[0])[0];var b=s.g.reserve.filter(func(u):return u.id==row[1])[0]
  var za=State.Interstice.zone(s.data,a.id);var zb=State.Interstice.zone(s.data,b.id)
  if za==zb:
   ck(site(s,"interstice",State.Interstice.ZONES[za].point),"near same-habitat pair")
   ck(s.coherence_specimen_pair(za,a.specimen_id,b.specimen_id,P),"reciprocal pair "+a.id+"/"+b.id)
  else:
   ck(site(s,"interstice","interstice-resonance"),"near existing resonance gallery")
   var pair=s.coherence_gallery_pairs().filter(func(q):return q.a in [a.specimen_id,b.specimen_id] and q.b in [a.specimen_id,b.specimen_id])
   ck(pair.size()==1 and s.coherence_gallery_pair(pair[0].a,pair[0].b,P),"cross-habitat pair safely compared")
  ck(s.g.coherence.relationships[a.specimen_id].peers.has(b.specimen_id) and s.g.coherence.relationships[b.specimen_id].peers.has(a.specimen_id),"reciprocal stable specimen identities")
 ck(s.return_from_interstice().ok,"return to actual anchored location")
 ck(s.save_case(P),"save complete supplemental history")
 var restored=State.new();ck(restored.load_case(P) and restored.g.coherence==s.g.coherence,"restore all supplemental history")
 var saved=s.g.coherence.duplicate(true)
 s.g.coherence.findings["invented"]={"kind":"survey","species":"AWE-001"}
 ck(not s.save_case(P),"fabricated finding rejected at save boundary");s.g.coherence=saved
 var old=s.g.coherence.duplicate(true);s.g.coherence.relationships={"unknown":{"actions":[],"peers":[]}}
 ck(not s.save_case(P),"unknown specimen rejected");s.g.coherence=old
 var sid=s.g.coherence.relationships.keys()[0];var valid=s.g.coherence.duplicate(true)
 s.g.coherence.relationships[sid].actions.append("invalid-action")
 ck(not s.save_case(P),"unknown preference rejected");s.g.coherence=valid
 var portable=JSON.parse_string(s.portable_record().get_string_from_utf8());portable.case.coherence.findings["bogus"]={"kind":"puzzle","inputs":[0]}
 ck(not s.stage_portable_record(JSON.stringify(portable).to_utf8_buffer()).get("ok",true),"portable import rejects malformed history before activation")
 ck(not s.coherence_specimen_allowed("autonomous","unknown"),"no interaction outside containment")
 print("COHERENCE NATIVE ",checks," CHECKS ",fails," FAILURES")
 quit(0 if fails==0 else 1)
