extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func at_hingelet():
 var s=State.new();ck(s.load_case(OS.get_environment("ARCHIVE_FIXTURE")),"restore earned Astral Archive journey")
 s.set_ecology_enabled(false)
 var pts=s.field_points().filter(func(p):return p.id=="wild101")
 if pts.is_empty():return s
 var route=s.route(Vector2i(pts[0].x,pts[0].y))
 for d in route.steps:
  if not s.step(d.x,d.y):break
 ck(s.nearby("wild101") and s.interact("wild101").get("kind","")=="directExposureOffer","actual optional Hingelet offer")
 ck(s.start_direct_exposure("astral_archive:wild101").ok,"begin protagonist-only ritual")
 return s
func run():
 var s=at_hingelet()
 ck(s.direct_exposure_details().mode=="relation:v3" and s.direct_exposure_details().step==0,"actual fresh address mode")
 var prior=s.g.party.duplicate(true);var snapshot=s.g.duplicate(true)
 ck(not s.direct_exposure_action("inscribe").ok and s.g==snapshot,"unqualified bare inscription cannot commit")
 var r=s.direct_exposure_action("inscribe:archive")
 ck(r.ok and s.direct_exposure_details().step==0 and r.message.contains("observed relation"),"correct guess without observation rejected")
 ck(s.direct_exposure_action("observe").ok and s.direct_exposure_details().evidence,"observe physical survey")
 r=s.direct_exposure_action("inscribe:directorate")
 ck(r.ok and s.direct_exposure_details().step==0 and r.message.contains("borrowed memory"),"incorrect plausible address is rejected without progression")
 ck(s.save_case("user://convergence-ritual-mid.json"),"save partially investigated exposure")
 var restored=State.new();ck(restored.load_case("user://convergence-ritual-mid.json") and restored.direct_exposure_details()==s.direct_exposure_details(),"replay exact observation, wrong address and integrity after reload")
 # The first attempt intentionally made two bad choices; withdraw and restart
 # rather than granting integrity or editing the committed state.
 ck(restored.direct_exposure_action("withdraw").status=="withdrawn","withdraw safely")
 ck(restored.g.party==prior and restored.g.directExposure.resolved.is_empty(),"no fabricated acquisition or party damage")
 s=restored;ck(s.start_direct_exposure("astral_archive:wild101").ok,"retry actual site")
 for cmd in ["observe","inscribe:archive","ground","attune","anchor"]:
  ck(s.direct_exposure_action(cmd).ok,"commit "+cmd)
 ck(s.direct_exposure_details().step==4,"actual observed address and relations aligned")
 r=s.direct_exposure_action("seal")
 ck(r.ok and r.status=="bound" and s.g.party.size()==prior.size()+1 and s.g.party[-1].id=="AWE-101","qualified ritual awards canonical specimen once")
 ck(s.g.party[0]==prior[0] and s.g.directExposure.resolved.has("astral_archive:wild101"),"party untouched, receipt stored")
 ck(not s.direct_exposure_action("seal").ok and s.save_case("user://convergence-ritual-bound.json"),"duplicate seal rejected, bound record durable")
 restored=State.new();ck(restored.load_case("user://convergence-ritual-bound.json") and restored.g.party[-1].specimen_id==s.g.party[-1].specimen_id,"same specimen survives reload")
 # Existing persisted v2 receives exactly the old rules; controlled historical
 # log marker, then direct replay and canonical state action, not migration.
 s=at_hingelet();s.g.directExposure.active.actions=["relation:v2"]
 ck(s.save_case("user://convergence-ritual-legacy.json"),"older v2 active receipt accepted")
 restored=State.new();ck(restored.load_case("user://convergence-ritual-legacy.json") and restored.direct_exposure_details().mode=="relation:v2","legacy ritual mode preserved")
 for cmd in ["inscribe","ground","attune","anchor","seal"]:r=restored.direct_exposure_action(cmd)
 ck(r.get("status","")=="bound","legacy sequence remains valid")
 s=at_hingelet();prior=s.g.party.duplicate(true)
 for i in range(30):
  if not s.direct_exposure_active():break
  r=s.direct_exposure_action("inscribe:platform")
 ck(not s.direct_exposure_active() and r.get("status","")=="blackout" and s.g.party==prior and s.g.directExposure.resolved.is_empty(),"repeated wrong choices blackout recruit, no reward")
 print("CONVERGENCE RITUAL ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
