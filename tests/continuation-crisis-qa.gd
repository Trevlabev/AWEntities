extends SceneTree
const State=preload("res://scripts/State.gd")
var passed=0
var failed=0
func ck(ok:bool,label:String):
 if ok:passed+=1;print("PASS ",label)
 else:failed+=1;printerr("FAIL ",label)
func _initialize():
 var s=State.new()
 ck(s.load_case("user://episode-zero-post.json"),"genuinely earned finale record")
 if not s.has_method("start_next_chapter"):
  printerr("FAIL missing native chapter continuation");quit(1);return
 var route=s.route(Vector2i(4,5))
 for step in route.steps:ck(s.step(step.x,step.y),"walk to actual return record")
 ck(s.interact("story-caseboard").kind=="episodeConclusion","read printed return record")
 ck(s.g.returnSpine.future and s.g.flags.darkReunited,"June returned, future entry retained")
 var before=s.g.duplicate(true);var p=s.g.map
 ck(s.g.ordinaryHours.phase=="idle","Ordinary Hours not started")
 ck(s.interference_step("user://continuation-crisis.json").is_empty(),"no proximity-triggered premature crisis")
 var e=s.interference_postcredits("user://continuation-crisis.json")
 ck(not e.is_empty() and e.id=="INT-10" and s.g.interference.committed.has("INT-10"),"real localized post-finale crisis")
 if not e.is_empty():ck(s.interference_acknowledge(e.id,"user://continuation-crisis.json"),"crisis acknowledgement")
 var r=s.start_next_chapter("ordinary","user://continuation-crisis.json")
 ck(r.ok and s.g.ordinaryHours.phase=="collecting" and r.pages.size()>=3,"native organic story start")
 ck(s.g.returnSpine==before.returnSpine and s.g.flags.darkReunited,"June outcome preserved")
 ck(not s.start_next_chapter("ordinary","user://continuation-crisis.json").ok,"no repeated admission")
 var recovered=State.new();ck(recovered.load_case("user://continuation-crisis.json") and recovered.g.ordinaryHours.phase=="collecting","chapter and crisis persisted")
 print("CONTINUATION ",passed," passed / ",failed," failed");quit(int(failed>0))
