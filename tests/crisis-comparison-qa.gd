extends SceneTree
const S=preload("res://scripts/State.gd")
var passed=0
var failed=0
const SLOT="user://162-crisis-comparison.json"
func ck(ok:bool,caption:String):
 if ok:passed+=1;print("PASS ",caption)
 else:failed+=1;printerr("FAIL ",caption)
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 ck(s.has_method("crisis_comparison_offer") and s.has_method("file_crisis_comparison"),"native comparison authority exists")
 if failed>0:quit(1);return
 ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned Episode Zero record")
 if failed>0:quit(1);return
 ck(s.crisis_comparison_offer().is_empty(),"no compare before physical incident")
 var event=s.interference_postcredits(SLOT)
 ck(event.get("id")=="INT-10","canonical physical crisis committed")
 ck(s.crisis_comparison_offer().is_empty(),"pending witness cannot be bypassed")
 ck(s.interference_acknowledge("INT-10",SLOT),"acknowledge original witness")
 var offer=s.crisis_comparison_offer()
 ck(not offer.is_empty() and offer.get("stations",[]).size()==3,"three physically transformed banks available")
 var original=s.g.duplicate(true)
 ck(not s.file_crisis_comparison(["fracture","fold","water"],SLOT).get("ok",false) and s.g==original,"incorrect diagram makes no durable changes")
 ck(not s.file_crisis_comparison(["fold","fold","fracture"],SLOT).get("ok",false) and s.g==original,"duplicate readings cannot be attested")
 ck(not s.file_crisis_comparison(["fold","water","fracture"],"user://missing-dir/no.json").get("ok",false) and s.g==original,"failed persistence rolls back")
 var result=s.file_crisis_comparison(["fold","water","fracture"],SLOT)
 ck(result.get("ok",false),"three matched physical observations filed")
 ck(s.g.observations.has("crisis-independent-banks") and s.g.interference==original.interference and s.g.credits==original.credits,"native original evidence, no new flags or farmable reward")
 ck(not s.file_crisis_comparison(["fold","water","fracture"],SLOT).get("ok",false),"no duplicate record reward")
 ck(not s.institutional_record("crisis-independent-banks").is_empty(),"readable archived original comparison")
 var restored=S.new()
 ck(restored.load_case(SLOT) and restored.g.observations.has("crisis-independent-banks"),"actual save reload retains finding")
 var opening=restored.start_next_chapter("ordinary",SLOT)
 ck(opening.get("ok",false) and opening.pages.any(func(p):return p.get("role","")=="vale" and p.get("text","").contains("three banks")),"Vale recalls the optional fieldwork naturally")
 ck(restored.g.flags.darkReunited and restored.g.returnSpine.future,"authentic June return preserved")
 print("CRISIS COMPARISON ",passed,"/",passed+failed)
 quit(int(failed>0))
