extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool, desc:String):
 if ok:print("PASS "+desc)
 else:failures+=1;push_error("FAIL "+desc)
func _initialize():call_deferred("run")
func at(s,id:String):
 var p=s.map_data().points.filter(func(v):return v.id==id)[0]
 for direction in s.route(Vector2i(p.x,p.y)).steps:ck(s.step(direction.x,direction.y),"valid field step")
 return s.interact(id)
func run():
 for response in ["ground","trace"]:
  var s=State.new()
  ck(s.has_method("june_search_details"),"persistent June search projection exists")
  if not s.has_method("june_search_details"):quit(1);return
  ck(not s.june_search_details().available,"no early station clue shown")
  s.g.flags.register=true
  at(s,"story-punchclock");at(s,"story-quality-misdirected-mail")
  s.visit("orientation");at(s,"briefing");at(s,"call")
  ck(s.choose_orientation_response(response).ok,"choose legitimate route "+response)
  var result=at(s,s.prologue_response_target())
  ck(s.g.orientationEvent.stage=="ready" and result.get("pages",[]).size()>0,"physical response has authored reaction "+response)
  at(s,"briefing")
  ck(not s.june_search_details().available,"new search not yet opened")
  var resolved=s.resolve_orientation_debrief("restricted" if response=="ground" else "witness")
  ck(resolved.ok and resolved.pages.any(func(p):return p.get("sceneAction","")=="rhea_depart"),"Rhea visibly leaves for the lab after filing")
  var june=s.june_search_details()
  ck(june.available and june.stage=="preparation" and "partner" in june.body.to_lower(),"June search remains open immediately after safe briefing")
  ck("june" in s.attendance_objective().to_lower() and "lab" in s.attendance_objective().to_lower(),"HUD identifies ongoing missing person and next step")
  s.save_case("user://first-payoff-"+response+".json")
  var restored=State.new()
  ck(restored.load_case("user://first-payoff-"+response+".json") and restored.june_search_details()==june,"the real open search survives restoration")
  ck(restored.g.orientationDebrief==s.g.orientationDebrief,"privacy choice persists unchanged")
  s.g.flags.deployed=true
  ck(s.june_search_details().stage=="awaiting_route" and "twelve pines" in s.june_search_details().body.to_lower(),"field clearance gives precise first chapter route")
  s.g.liminalChapter.hook=true
  ck(s.june_search_details().stage=="search" and "north of field operations" in s.june_search_details().body.to_lower(),"filed case reveals launch route")
  s.g.flags.astralFiled=true
  ck(s.june_search_details().stage=="return_report" and "11:17" in s.june_search_details().body,"ticket lead requires return report")
  s.g.liminalChapter.astral_return=true
  ck(s.june_search_details().stage=="station" and "11:17" in s.june_search_details().body,"ticket leads to station after return report")
  s.g.flags.darkFiled=true;s.g.flags.darkReunited=true
  ck(s.june_search_details().stage=="reunited" and "safe" in s.june_search_details().body.to_lower(),"rescue concludes only after actual reunion flag")
 quit(1 if failures else 0)
