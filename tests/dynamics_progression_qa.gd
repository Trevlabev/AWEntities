extends SceneTree
const State=preload("res://scripts/State.gd")
const Growth=preload("res://scripts/EntityProgression.gd")
var checks=0
var fails=0
func ck(ok:bool,what:String):
 if ok:checks+=1;print("PASS ",what)
 else:fails+=1;push_error(what)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 var u=s.unit("AWE-023",13);u.ics={"bond":0,"discoveries":["unrelated-observation"]}
 ck(not Growth.meets_evidence(s.data,u,{"research":{}},"route_reading"),"unrelated discovery does not qualify a special route evolution")
 var h=s.unit("AWE-016",8);h.hp=5
 var outcome=Growth.manifested(s.data,h,s.g)
 var target_max=h.maxHp+int(s.data.entities["AWE-017"].hp)-int(s.data.entities["AWE-016"].hp)
 ck(not outcome.is_empty() and outcome.to=="AWE-017" and outcome.unit.hp==maxi(1,roundi(float(h.hp)*target_max/h.maxHp)),"Flickit manifestation preserves HP percentage, not free healing")
 h.hp=0
 var fainted=Growth.manifested(s.data,h,s.g)
 ck(not fainted.is_empty() and fainted.unit.hp==0,"fainted partner remains fainted after manifestation")
 var edges=0
 for family in s.data.family_progression.values():
  for i in range(family.forms.size()-1):
   var id=str(family.forms[i]);var next=str(family.forms[i+1]);var minimum=int(family.levels[i]);var key=str(family.evidence[i])
   var owned=s.unit(id,minimum);owned.ics={"bond":12,"discoveries":[]};owned.specimen_id="ICS-00000001";owned.xp=7
   owned.pp[owned.moves[0]]=1
   var proof={"research":{}}
   ck(ResourceLoader.exists("res://assets/sprites/"+next+"-front.png") and ResourceLoader.exists("res://assets/sprites/"+next+"-back.png"),"actual target art "+id+" -> "+next)
   if key.is_empty():
    ck(Growth.manifestation(s.data,owned,proof).ready,"ordinary level threshold "+id)
   else:
    var req=family.specimen_requirements.get(key,{})
    ck(not req.is_empty() and req.species==id,"explicit source specimen rule "+id)
    ck(not Growth.manifestation(s.data,owned,proof).ready,"no discovery no evolution "+id)
    owned.ics.discoveries=["unrelated-observation"]
    proof.research[id]={"proof":{"ics_"+str(req.discovery):true}}
    ck(not Growth.manifestation(s.data,owned,proof).ready,"another specimen's proof fails "+id)
    owned.ics.discoveries=[str(req.discovery)]
    if req.has("case_proof"):proof.research[id].proof[req.case_proof]=true
    ck(Growth.manifestation(s.data,owned,proof).ready,"exact individual observation permits "+id)
   var old=owned.duplicate(true);owned.level=minimum-1
   ck(not Growth.manifestation(s.data,owned,proof).ready,"one level below blocked "+id)
   owned=old;owned.hp=maxi(1,int(owned.maxHp/3))
   var result=Growth.manifested(s.data,owned,proof)
   ck(not result.is_empty() and result.to==next,"actual evolution edge "+id+" -> "+next)
   if not result.is_empty():
    ck(result.unit.specimen_id==owned.specimen_id and result.unit.xp==owned.xp and result.unit.ics==owned.ics and result.unit.level==owned.level and result.unit.pp==owned.pp,"identity, XP, evidence, PP preserved "+id)
    ck(result.unit.hp==maxi(1,roundi(float(owned.hp)*result.unit.maxHp/owned.maxHp)),"proportional health "+id)
   edges+=1
 ck(edges==37,"all 37 canonical progression edges verified")
 print("DYNAMICS METAMORPH II ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
