extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func reach_anchor(s:S)->bool:
 var route=s.route(Vector2i(14,20))
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return s.nearby("interstice-return")
func run():
 var s=S.new();ck(s.load_case("user://visitor-before-filing.json"),"genuine pre-visitor fixture")
 if not s.has_method("meridian_anchor_offer"):
  ck(false,"local anchor manifestation missing");quit(1);return
 ck(reach_anchor(s) and not s.meridian_anchor_offer(),"no physical crisis before optional receipt")
 var v=S.new();ck(v.load_case("user://visitor-case.json"),"genuine filed visitor case")
 var prior=v.g.duplicate(true)
 ck(not v.file_meridian_anchor_witness("user://anchor-case.json").ok and v.g==prior,"remote filing rejected")
 ck(reach_anchor(v) and v.meridian_anchor_offer(),"real approach admits local crisis")
 prior=v.g.duplicate(true)
 ck(not v.file_meridian_anchor_witness("user://nonexistent-folder/anchor.json").ok and v.g==prior,"failed native save rollback")
 var result=v.file_meridian_anchor_witness("user://anchor-case.json")
 ck(result.ok and v.g.observations.has("meridian-divided-return-anchor"),"actual native witness recorded")
 var lines="\n".join(result.pages.map(func(p):return str(p.text)))
 ck(lines.contains("emergency county oversight tonight") and lines.contains("I won't open a door"),"Rao announces concrete escalation and Mercer refuses access")
 var expected=prior.duplicate(true);expected.observations.append("meridian-divided-return-anchor")
 ck(v.g==expected,"only native observation changes, original return relation intact")
 ck(not v.institutional_record("meridian-divided-return-anchor").is_empty(),"actual archive entry retained")
 ck(not v.file_meridian_anchor_witness("user://anchor-case.json").ok,"no duplicate witness")
 var restored=S.new();ck(restored.load_case("user://anchor-case.json"),"manifested anchor saves")
 ck(restored.return_from_interstice().ok and restored.position()==Vector2i(prior.vestibule.projection.x,prior.vestibule.projection.y) and restored.g.map==prior.vestibule.projection.map,"true original return location retained")
 ck(restored.g.deadAirChapter==prior.deadAirChapter and restored.g.reserve==prior.reserve and restored.g.party==prior.party,"no route, creature or custody changes")
 var forged=restored.g.duplicate(true);forged.observations.erase("meridian-unissued-visitor-receipt")
 ck(not restored.meridian_anchor_history_valid(forged),"unearned anchor witness rejected")
 print("MERIDIAN ANCHOR ",n," checks / ",f," failures");quit(0 if f==0 else 1)
