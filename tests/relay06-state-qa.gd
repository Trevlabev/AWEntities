extends SceneTree
const State=preload("res://scripts/State.gd")
var passed=0
var failed=0
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;printerr("FAIL ",label)
func at(s:State,id:String):
 var p=s.field_points().filter(func(q):return q.id==id)
 if p.is_empty():return false
 s.g.x=p[0].x;s.g.y=p[0].y
 return true
func _initialize():
 var s=State.new()
 if not s.load_case("user://relay06-old-record.json"):
  printerr("FAIL old earned record could not load");quit(1);return
 check(s.g.deadAirChapter.phase=="closed","old case closed")
 if not s.g.deadAirChapter.has("relay"):
  printerr("FAIL no migrated Relay 06 state");quit(1);return
 var custody=s.g.deadAirChapter.custody
 check(s.g.deadAirChapter.relay.phase=="idle","old record defaults to unaccepted")
 check(not s.flag("deadAirRelayAccepted"),"new region initially gated")
 s.visit("operations");check(at(s,"chapter2-assignment"),"assignment exists")
 check(s.chapter2_action("chapter2-assignment","relay_accept","user://relay06-qa.json").get("ok",false),"accept via native interaction")
 check(s.g.deadAirChapter.relay.phase=="accepted","accept persisted")
 check(s.flag("deadAirRelayAccepted"),"gate opened")
 s.visit("broadcast_ridge");s.g.x=2;s.g.y=20
 var d=s.map_data().doors.filter(func(q):return q.to=="switchback_village")
 check(not d.is_empty() and s.door_open(d[0]),"actual door connection")
 s.visit("switchback_village")
 check(at(s,"chapter2-relay-lena"),"village Lena")
 check(s.chapter2_action("chapter2-relay-lena","relay_consent","user://relay06-qa.json").get("ok",false),"witness consent")
 for key in ["flood_log","rain_gauge","retained_phrase"]:
  check(at(s,"chapter2-relay-"+key),"evidence point "+key)
  check(s.chapter2_action("chapter2-relay-"+key,"relay_record","user://relay06-qa.json").get("ok",false),"record "+key)
 check(at(s,"chapter2-relay-compare"),"comparison point")
 check(not s.chapter2_action("chapter2-relay-compare","relay_inevitable","user://relay06-qa.json").get("ok",false),"wrong inference rejects")
 check(s.chapter2_action("chapter2-relay-compare","relay_conditional","user://relay06-qa.json").get("ok",false),"conditional warning verified")
 check(s.flag("deadAirRelayVerified"),"gorge unlocked")
 s.visit("relay_gorge")
 check(at(s,"chapter2-relay-morrowcall"),"boss approach")
 check(s.chapter2_action("chapter2-relay-morrowcall","relay_battle","user://relay06-qa.json").get("ok",false),"actual unique native boss begins")
 check(s.g.battle.kind=="morrowcall" and s.g.battle.phase_cap==3,"distinct three-stage battle")
 check(s.data.entities.size()==151 and not s.data.entities.has("unique-morrowcall"),"registry unchanged")
 check(s.bind_chance("Standard")==0.0,"unique manifestation cannot enter normal binding")
 check(s.save_case("user://relay06-qa.json"),"boss save")
 var s2=State.new();check(s2.load_case("user://relay06-qa.json"),"boss reload")
 check(s2.g.battle.enemy.id=="unique-morrowcall","unique battle restored")
 check(s2.g.deadAirChapter.custody==custody,"old custody preserved")
 print("RELAY06 NATIVE ",passed," passed / ",failed," failed")
 quit(int(failed>0))
