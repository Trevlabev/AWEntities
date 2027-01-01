extends SceneTree
const S=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func _initialize():call_deferred("run")
func check(v:bool,desc:String):
 if v:pass_count+=1;print("PASS ",desc)
 else:fail_count+=1;printerr("FAIL ",desc)
func has_effect(s,kit:Array,effect:String)->bool:
 return kit.any(func(n):return str(s.data.moves[n].get("effect",""))==effect)
func usable(s,u,n:String)->bool:
 return int(u.get("pp",{}).get(n,s.data.moves[n].get("pp",0)))>0
func attacks(s,u,kit:Array)->Array:
 return kit.filter(func(n):return int(s.data.moves[n].get("power",0))>0 and usable(s,u,n))
func run():
 var s=S.new()
 assert(s.load_case("user://scene-witness-protect.json") and s.g.party[0].id=="AWE-004")
 var prior=s.g.duplicate(true)
 var x=S.Progression.award(s.data,s.g.party[0],14).unit
 var morph=S.Progression.manifested(s.data,x,s.g)
 assert(not morph.is_empty() and morph.to=="AWE-005")
 var u=morph.unit
 var kit=S.Progression.recommended_equipped(s.data,u)
 print("LATTIX KIT ",kit)
 check(kit.has("Resonant Lattice"),"Lattix retains actual signature")
 check(kit.has("Strike"),"Lattix has usable Neutral fallback against Patterned resistance")
 check(not has_effect(s,kit,"consume_mark") or has_effect(s,kit,"mark"),"No unsupported Consume Mark when Lattix has learned mark generator")
 check(kit.filter(func(n):return s.data.moves[n].get("effect")=="suppress").size()<=1,"No redundant suppress at expense of coverage")
 check(attacks(s,u,kit).size()>=1 and kit.size()<=4 and kit.all(func(n):return u.moves.has(n)),"Only learned techniques, usable damage, at most four")
 check(s.g==prior,"Read-only recommendation and controlled projected evolution preserve genuine state")
 var total=0
 for id in ["AWE-001","AWE-004","AWE-007","AWE-010","AWE-050","AWE-081","AWE-099","AWE-100","AWE-013","AWE-022"]:
  var member=s.unit(id,9)
  var q=S.Progression.recommended_equipped(s.data,member);total+=1
  var usable_known=member.moves.filter(func(n):return s.data.moves.has(n) and not n in S.Progression.PROCEDURES and usable(s,member,n))
  var has_usable_damage=attacks(s,member,usable_known).size()>0
  check(q.size()<=4 and q.all(func(n):return member.moves.has(n) and not n in S.Progression.PROCEDURES),id+" legal learned kit")
  check(not has_usable_damage or attacks(s,member,q).size()>0,id+" usable damage remains")
  check(not has_effect(s,usable_known,"mark") or not has_effect(s,q,"consume_mark") or has_effect(s,q,"mark"),id+" conditional mark interaction resolved")
 var exhausted=u.duplicate(true)
 for n in exhausted.moves:
  if s.data.moves[n].get("type")!="Neutral" and int(s.data.moves[n].get("power",0))>0:exhausted.pp[n]=0
 var exhausted_kit=S.Progression.recommended_equipped(s.data,exhausted)
 check(exhausted_kit.has("Strike") and usable(s,exhausted,"Strike"),"Exhausted Patterned attacks retain playable fallback")
 print("RECOMMENDATION WITNESS ",pass_count," pass / ",fail_count," fail")
 quit(1 if fail_count else 0)
