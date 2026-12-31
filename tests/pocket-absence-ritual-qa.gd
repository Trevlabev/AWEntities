extends SceneTree
const State=preload("res://scripts/State.gd")
const SITE="thirteen:wild125"
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:failures+=1;printerr("FAIL ",why)
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for v in r.steps:
  if not s.step(v.x,v.y):return false
 return true
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func near_point(s,id:String)->bool:
 var points=s.field_points().filter(func(p):return p.id==id)
 return points.size()==1 and go(s,Vector2i(points[0].x,points[0].y)) and s.nearby(id)
func earned():
 var s=State.new()
 if not s.load_case("user://return-carrier-field.json"):return null
 s.set_ecology_enabled(false)
 if s.g.map!="thirteen" or not near_point(s,"wild125"):return null
 return s
func run():
 var s=earned()
 ck(s!=null,"real earned Room XIII checkpoint and native route to Pocket Absence")
 if s==null:quit(1);return
 ck(State.DirectExposure.optional_site(SITE),"Pocket Absence has a native optional direct exposure")
 if not State.DirectExposure.optional_site(SITE):quit(1);return
 var before=s.g.party.duplicate(true)
 ck(s.start_direct_exposure(SITE).is_empty(),"cannot start direct ritual before independent field reading")
 var d=s.field_phenomenon_details("wild125")
 ck(not d.is_empty() and not d.get("direct_ritual",false),"reading is not a fake pre-unlocked ritual")
 ck(s.read_field_phenomenon("wild125").get("ok",false),"actual field reading obtained with partner")
 ck(s.field_phenomenon_details("wild125").get("direct_ritual",false),"reading admits genuine voluntary direct exposure option")
 var combat=State.new()
 ck(s.save_case("user://pocket-read.json") and combat.load_case("user://pocket-read.json"),"reading preserved across native reload")
 ck(combat.interact("wild125").get("kind","")=="battle" and combat.g.battle.enemy.id=="AWE-125","ordinary partner combat remains a real alternate option")
 ck(not combat.direct_exposure_active(),"alternate fight does not fabricate ritual")
 ck(s.start_direct_exposure(SITE).get("ok",false),"recruit enters native direct ritual")
 ck(s.direct_exposure_details().mode==State.DirectExposure.WITNESS_MODE and s.direct_exposure_details().step==0,"original witness engine owns progression")
 ck(s.direct_exposure_details().feedback.contains("space"),"Pocket Absence has a specific initial reaction")
 ck(s.direct_exposure_action("seal").status=="active" and s.direct_exposure_details().step==0,"premature sealing cannot bind")
 ck(s.direct_exposure_action("observe").status=="active" and s.direct_exposure_details().evidence,"independent observations expose real evidence")
 ck(s.direct_exposure_details().clue.contains("empty"),"evidence conveys a visible vacancy invariant")
 ck(s.direct_exposure_action("inscribe:person").status=="active" and s.direct_exposure_details().step==0,"incorrect interpretation costs exposure without establishing evidence")
 ck(s.direct_exposure_action("withdraw").status=="withdrawn" and s.g.party.size()==before.size() and not s.g.directExposure.resolved.has(SITE),"withdraw without reward; encounter remains")
 ck(s.start_direct_exposure(SITE).get("ok",false),"retry admitted from actual same site")
 ck(s.direct_exposure_action("observe").status=="active","observes before committing interpretation")
 ck(s.direct_exposure_action("inscribe:vacancy").status=="active" and s.direct_exposure_details().relations.has("inscribe"),"attest to the unoccupied place rather than person/chair")
 ck(s.direct_exposure_action("anchor").status=="active" and not s.direct_exposure_details().relations.has("anchor"),"can't anchor an unprotected empty place")
 ck(s.direct_exposure_action("shield").status=="active" and s.direct_exposure_details().relations.has("shield"),"protecting empty space establishes distinctive relationship")
 ck(s.save_case("user://pocket-mid.json"),"save real intermediate ritual")
 var resumed=State.new()
 ck(resumed.load_case("user://pocket-mid.json") and resumed.direct_exposure_details()==s.direct_exposure_details(),"replay restores actual evidence and protective response")
 s=resumed
 for action in ["anchor","attune"]:
  ck(s.direct_exposure_action(action).status=="active" and s.direct_exposure_details().relations.has(action),"earned relation "+action)
 var result=s.direct_exposure_action("seal")
 ck(result.get("status","")=="bound" and result.get("species","")=="AWE-125","successful voluntary binding, correct canonical species")
 ck(s.g.party.size()==before.size()+1 and s.g.party[-1].id=="AWE-125","awarded precisely one individual")
 ck(s.g.fieldPopulation.resolved.get(SITE,"")=="contained" and s.field_points().all(func(p):return p.id!="wild125"),"native individual removed from the map")
 ck(s.g.research["AWE-125"].proof.direct_ritual and s.case_proof_recorded("goodIntentions",s.g.research["AWE-125"]),"native Good Intentions proof recognized")
 ck(not s.start_direct_exposure(SITE).get("ok",false),"no duplicate binding")
 ck(s.save_case("user://pocket-complete.json"),"save resolved native encounter")
 var loaded=State.new()
 ck(loaded.load_case("user://pocket-complete.json") and loaded.g.directExposure.resolved[SITE]==s.g.directExposure.resolved[SITE] and loaded.field_points().all(func(p):return p.id!="wild125"),"resolved creature and exact specimen identity survive reload")
 s=loaded
 ck(door(s,"hall") and door(s,"motel") and door(s,"office"),"native route back through the actual motel to Good Intentions")
 ck(near_point(s,"quest-goodIntentions"),"actual field case sign accessible")
 var info=s.interact("quest-goodIntentions")
 ck(not info.is_empty() and s.quest_status("goodIntentions")=="ready","existing optional case recognizes the genuine binding")
 ck(str(info.message).contains("extra chair") and str(info.message).contains("Room XIII"),"missing log gives human stakes and an actionable location")
 var credits=s.g.credits
 var closure=s.interact("quest-goodIntentions")
 ck(s.quest_status("goodIntentions")=="complete" and s.g.credits==credits+25,"existing one-time optional quest reward")
 ck(str(closure.message).contains("of its own accord") and str(closure.message).contains("No chair, guest or belonging"),"actual voluntary ritual has its own authored human payoff")
 var aftercare=s.interact("quest-goodIntentions")
 ck(s.g.credits==credits+25 and str(aftercare.message).contains("A place is to be kept open"),"closed case retains meaningful aftercare and cannot pay twice")
 var fail=earned()
 ck(fail!=null and fail.read_field_phenomenon("wild125").ok and fail.start_direct_exposure(SITE).ok,"fresh independent failure branch")
 var original_size=fail.g.party.size()
 var last={}
 for i in 20:
  if not fail.direct_exposure_active():break
  last=fail.direct_exposure_action("seal")
 ck(last.get("status","")=="blackout" and fail.g.party.size()==original_size and not fail.g.directExposure.resolved.has(SITE),"blackout preserves partner and encounter")
 ck(fail.position()==Vector2i(2,6),"blackout returns to valid Room XIII refuge")
 print("POCKET ABSENCE ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
