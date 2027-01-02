extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func run():
 var s=S.new();ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"actual anchor witness and true return")
 if not s.has_method("meridian_oversight_pending"):
  ck(false,"native in-person hearing missing");quit(1);return
 var point=s.field_points().filter(func(p):return p.id==s.MERIDIAN_OVERSIGHT_POINT)
 ck(point.size()==1 and s.meridian_oversight_pending(),"actual optional visitor admitted in ordinary Operations")
 if point.is_empty():quit(1);return
 var q=point[0];var before=s.g.duplicate(true)
 ck(not s.file_meridian_oversight("user://hearing.json").ok and s.g==before,"no remote hearing filing")
 var route=s.route(Vector2i(q.x,q.y));ck(not route.is_empty(),"actual reachable visitor point")
 for step in route.steps:
  if not s.step(step.x,step.y):quit(1);return
 ck(s.nearby(s.MERIDIAN_OVERSIGHT_POINT) and not s.meridian_oversight_offer().is_empty(),"native actual contact")
 before=s.g.duplicate(true)
 ck(not s.file_meridian_oversight("user://nonexistent-folder/hearing.json").ok and s.g==before,"failed save restores existing case")
 var result=s.file_meridian_oversight("user://hearing.json")
 ck(result.ok and result.pages.size()>=8,"actual authored in-person dialogue")
 var words="\n".join(result.pages.map(func(p):return str(p.text)))
 ck(words.contains("girl in the county") and words.contains("I gave her a date") and words.contains("veto over every missing-person case"),"credible Rao motivation and antagonistic agency")
 ck(words.contains("lost their shelter") and words.contains("people who live on that land get to refuse"),"earned harm and Rhea's response")
 var expected=before.duplicate(true);expected.observations.append(s.MERIDIAN_OVERSIGHT_ID)
 ck(s.g==expected,"only native hearing receipt changes; custody and return unchanged")
 ck(not s.meridian_oversight_pending() and s.field_points().all(func(p):return p.id!=s.MERIDIAN_OVERSIGHT_POINT),"no persistent obsolete visitor point")
 ck(not s.file_meridian_oversight("user://hearing.json").ok,"cannot replay hearing")
 ck(not s.institutional_record(s.MERIDIAN_OVERSIGHT_ID).is_empty(),"actual archive petition")
 ck(not s.meridian_petition_at_board(),"no remote physical petition access")
 var board=s.route(Vector2i(4,5));ck(not board.is_empty(),"native path to existing incident board")
 for step in board.steps:
  if not s.step(step.x,step.y):quit(1);return
 var snapshot=s.g.duplicate(true)
 ck(s.meridian_petition_at_board() and s.institutional_record(s.MERIDIAN_OVERSIGHT_ID).public_body.contains("No threshold access granted") and s.g==snapshot,"physical petition available with authentic refusal; read is not mutation")
 var restored=S.new();ck(restored.load_case("user://hearing.json"),"hearing recorded across saves")
 var m=S.DirectorateContinuity.context(restored,"deploy")
 ck(m.pages[0].text.contains("delivered her petition in person"),"Mercer acknowledges completed visit without stale offer")
 var old=S.new();ck(old.load_case("user://visitor-case.json") and old.return_from_interstice().ok and not old.meridian_oversight_pending(),"visitor does not appear before anchor witness")
 print("MERIDIAN OVERSIGHT ",n," checks / ",f," failures");quit(0 if f==0 else 1)
