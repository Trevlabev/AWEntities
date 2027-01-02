extends SceneTree
const State=preload("res://scripts/State.gd")
const RECORD="meridian-switchback-trial"
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func run():
 var s=State.new()
 ck(s.load_case("user://switchback-before-consent.json"),"native earned Switchback arrival")
 ck(s.g.map=="switchback_village" and s.g.deadAirChapter.relay.phase=="accepted" and s.nearby("chapter2-relay-lena"),"actual Lena consent is available")
 var before=s.g.duplicate(true)
 ck(s.institutional_record(RECORD).is_empty(),"no invented pre-trial record")
 var failed=s.chapter2_action("chapter2-relay-lena","relay_consent","user://no-directory/never.json")
 ck(not failed.ok and s.g==before,"failed native write preserves case")
 var result=s.chapter2_action("chapter2-relay-lena","relay_consent","user://switchback-trial.json")
 ck(result.ok and s.g.deadAirChapter.relay.consent and s.g.deadAirChapter.relay.phase=="collecting","consent and legitimate original progression")
 ck(s.g.observations.has(RECORD) and s.g.observations.count(RECORD)==1,"actual trial receipt filed once")
 ck(result.pages.any(func(p):return str(p.speaker).contains("RAO") and str(p.text).contains("I authorized")),"mandatory dialogue names Meridian's action and responsibility")
 ck(result.pages.any(func(p):return str(p.speaker).contains("LENA") and str(p.text).contains("lost its shelter")),"resident consequence concretely stated")
 var rec=s.institutional_record(RECORD)
 ck(not rec.is_empty() and rec.get("text","").contains("suspended") or not rec.is_empty() and rec.get("text","").contains("halted"),"searchable incident record with action and suspension")
 ck(s.g.deadAirChapter.relay.records.is_empty() and s.g.credits==before.credits and s.g.party==before.party,"no fabricated field records or rewards")
 var old_point=s.data.maps.switchback_village.obstacles[1]
 ck(old_point.asset=="survey-cabin" and old_point.x==11 and old_point.y==2,"original cabin collision unchanged")
 var again=s.chapter2_action("chapter2-relay-lena","relay_consent","user://switchback-trial.json")
 ck(not again.ok and s.g.observations.count(RECORD)==1,"no repeated trial or admission")
 var reopened=State.new();ck(reopened.load_case("user://switchback-trial.json") and reopened.g.observations.has(RECORD),"real receipt persists on reload")
 ck(reopened.chapter2_offer("chapter2-relay-lena").message.contains("cabin remains unsafe"),"visited character acknowledges actual consequence")
 var old=State.new();ck(old.load_case("user://188-relay.json") and not old.g.observations.has(RECORD) and old.institutional_record(RECORD).is_empty(),"older completed save does not invent trial")
 var invalid=State.new();invalid.load_case("user://switchback-before-consent.json");invalid.g.observations.append(RECORD)
 ck(not invalid.save_case("user://bad-trial.json"),"forged trial rejected before consent")
 print("SWITCHBACK TRIAL ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
