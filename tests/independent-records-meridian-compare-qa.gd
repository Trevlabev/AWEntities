extends SceneTree
const S=preload("res://scripts/State.gd")
const RIDGE="chapter2-meridian-case"
const ALDER="alder-meridian-case"
const COMP="meridian-independent-clocks"
const SHARED="meridian-calibration-shared"
const HELD="meridian-calibration-held"
var n=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:failures+=1;printerr("FAIL ",msg)
func place(s,area,at):
 s.visit(area);s.g.x=at.x;s.g.y=at.y
func approach(s,id):
 for i in range(120):
  if s.nearby(id):return true
  var target={}
  for p in s.field_points():
   if str(p.id)==id:target=p;break
  if target.is_empty():return false
  var r=s.route(Vector2i(target.x,target.y))
  if r.get("steps",[]).is_empty():return false
  var d=r.steps[0]
  if not s.step(d.x,d.y) or s.g.battle!=null:return false
 return false
func action(s,id,a,path):
 if not approach(s,id):return {}
 return s.meridian_case_action(id,a,path)
func run():
 for choice in ["meridian_share","meridian_hold"]:
  var s=S.new()
  ck(s.load_case("user://188-warning-return-before.json"),"genuine earlier earned campaign checkpoint")
  s.set_ecology_enabled(false)
  var path="user://meridian-"+choice+".json"
  place(s,"broadcast_ridge",Vector2i(3,17))
  ck(s.has_method("meridian_pair_offer"),"native optional cross-site comparison exists")
  if not s.has_method("meridian_pair_offer"):
   ck(false,"missing comparison implementation");continue
  ck(approach(s,RIDGE),"legal route to original ridge instrument")
  ck(s.meridian_pair_offer().is_empty(),"requires independent Alder label")
  ck(action(s,RIDGE,"meridian_read",path).get("ok",false),"native ridge label recorded")
  ck(s.meridian_pair_offer().is_empty(),"ridge label is not both sources")
  place(s,"alder_town",Vector2i(3,10))
  ck(action(s,ALDER,"meridian_read",path).get("ok",false),"native Alder label recorded")
  ck(s.meridian_pair_offer().is_empty(),"physical comparison not accessible remotely")
  place(s,"broadcast_ridge",Vector2i(3,17))
  ck(approach(s,RIDGE),"walk to original ridge kit again")
  ck(not s.meridian_pair_offer().is_empty(),"both authenticated original labels admit comparison")
  ck(s.institutional_record(COMP).is_empty(),"unearned comparison not shown in archive")
  var snapshot=s.g.duplicate(true)
  ck(not s.file_meridian_pair(["ridge"],path).get("ok",false) and s.g==snapshot,"one reading cannot file comparison")
  ck(not s.file_meridian_pair(["ridge","ridge"],path).get("ok",false) and s.g==snapshot,"duplicate reading cannot file")
  ck(not s.file_meridian_pair(["other","alder"],path).get("ok",false) and s.g==snapshot,"wrong source rejected")
  ck(not s.meridian_case_action(RIDGE,choice,path).get("ok",false) and s.g==snapshot,"custody choice cannot bypass physical examination")
  var filed=s.file_meridian_pair(["ridge","alder"],path)
  ck(filed.get("ok",false) and s.g.observations.has(COMP),"two independent records commit")
  ck(filed.get("pages",[]).any(func(p):return "11:17" in str(p.text)),"specific cross-domain recurrence acknowledged")
  ck(not s.institutional_record(COMP).is_empty(),"native case archive exposes only recorded comparison")
  ck(s.g.credits==snapshot.credits and s.g.deadAirChapter==snapshot.deadAirChapter,"no fake reward, forecast or quest mutation")
  ck(not s.file_meridian_pair(["alder","ridge"],path).get("ok",false),"comparison cannot be filed twice")
  var selected=s.meridian_case_action(RIDGE,choice,path)
  ck(selected.get("ok",false),"explicit custody choice through native kit")
  var id=SHARED if choice=="meridian_share" else HELD
  var other=HELD if choice=="meridian_share" else SHARED
  ck(s.g.observations.has(id) and not s.g.observations.has(other),"mutually exclusive persistent custody outcome")
  ck(not s.institutional_record(id).is_empty(),"selected outcome filed in native archive")
  ck(not s.meridian_case_action(RIDGE,"meridian_hold" if choice=="meridian_share" else "meridian_share",path).get("ok",false),"one custody decision only")
  var restored=S.new()
  ck(restored.load_case(path) and restored.g.observations.has(id),"save compatibility with new custody record")
  # Use native original committed INT-13 ledger; no fabricated flags.
  place(restored,"operations",Vector2i(11,8))
  if not restored.g.interference.committed.has("INT-13"):
   var event=restored.interference_step(path)
   if event.get("id","")=="INT-13":restored.interference_acknowledge("INT-13",path)
  if restored.g.interference.committed.has("INT-13"):
   var pages=restored.Interference.pages(restored,restored.Interference.by_id("INT-13"))
   ck(pages.any(func(p):return ("calibration copy" if choice=="meridian_share" else "kept your comparison") in str(p.text)),"Rao's final incident response respects actual choice")
  else:ck(false,"genuine warning return incident reachable")
 print("MERIDIAN COMPARISON ",n," checks ",failures," failures")
 quit(0 if failures==0 else 1)
