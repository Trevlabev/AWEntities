extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func at_phone(starter="AWE-004")->State:
 var s=State.new();s.choose(starter);s.g.flags.deployed=true;s.visit("motel");s.g.x=5;s.g.y=8
 return s
func run():
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var s=at_phone(starter);var before=s.g.party.duplicate(true)
  ck(s.interact("wild61").get("kind")=="directExposureOffer" and s.start_direct_exposure("motel:wild61").get("ok",false),"payphone starts distinct encounter for "+starter)
  ck(s.g.battle==null,"no partner battle")
  if not s.direct_exposure_active():quit(1);return
  ck(not s.step(0,-1) and not s.begin_battle("AWE-010","wild","Standard Environment",false),"movement and battle mutually excluded")
  var details=s.direct_exposure_details()
  ck(details.mode=="relation:v2" and details.next=="" and details.hazard=="psychic" and not str(details.clue).is_empty(),"evidence-led relation and visible hazard telegraph")
  var invalid=s.g.duplicate(true)
  ck(not s.direct_exposure_action("attack").get("ok",false) and s.g==invalid,"invalid action unchanged")
  s.direct_exposure_action("ground")
  var path="user://direct-active-"+starter+".json"
  ck(s.save_case(path),"active ritual saved")
  var loaded=State.new()
  ck(loaded.load_case(path) and loaded.direct_exposure_details()==s.direct_exposure_details(),"active ritual survives reload")
  s=loaded
  for cmd in ["attune","anchor","seal"]:s.direct_exposure_action(cmd)
  ck(not s.direct_exposure_active() and s.g.party.size()==2 and s.g.party[1].id=="AWE-061","one bound specimen joins")
  ck(s.g.party[0].hp==before[0].hp and s.g.party[0].xp==before[0].xp and s.g.party[0].specimen_id==before[0].specimen_id and s.g.party[0].pp==before[0].pp and s.g.research["AWE-061"].bound and int(s.g.research["AWE-061"].level)>=2,"party uninjured, investigation proof earned")
  var receipt=s.g.party[1].specimen_id
  ck(s.g.directExposure.resolved["motel:wild61"]==receipt and not s.direct_exposure_action("seal").get("ok",false),"one-time receipt")
  ck(s.interact("wild61").get("kind")=="dialogue" and s.g.party.size()==2,"settled site not farmable")
  ck(s.save_case(path) and loaded.load_case(path) and loaded.g.directExposure.resolved["motel:wild61"]==receipt,"resolved receipt survives")
 var fail=at_phone();var prior=fail.g.party.duplicate(true);fail.start_direct_exposure("motel:wild61")
 for n in range(20):
  if not fail.direct_exposure_active():break
  fail.direct_exposure_action("seal")
 ck(not fail.direct_exposure_active() and fail.position()==Vector2i(7,4) and fail.g.party==prior and fail.g.directExposure.resolved.is_empty(),"blackout at safe lobby, party and rewards unchanged")
 var w=at_phone();w.start_direct_exposure("motel:wild61");w.direct_exposure_action("withdraw")
 ck(not w.direct_exposure_active() and w.position()==Vector2i(5,8) and w.g.party.size()==1,"withdraw without reward")
 var far=at_phone();far.g.x=9;far.g.y=6
 ck(far.interact("wild61").is_empty() and not far.direct_exposure_active(),"remote admission refused")
 var full=at_phone()
 for i in range(5):full.g.party.append(full.owned_unit("AWE-010"))
 full.start_direct_exposure("motel:wild61")
 for cmd in ["ground","attune","anchor","seal"]:full.direct_exposure_action(cmd)
 ck(full.g.party.size()==6 and full.g.reserve.size()==1 and full.g.reserve[0].id=="AWE-061","full party routes actual bound specimen to reserve")
 var tamper=full.g.duplicate(true);tamper.directExposure.resolved["motel:wild61"]=full.g.party[0].specimen_id
 ck(not full.stage_portable_record(JSON.stringify({"native_version":1,"case":tamper}).to_utf8_buffer()).ok,"forged reward cannot reference unrelated specimen")
 var pending=at_phone();pending.start_direct_exposure("motel:wild61")
 tamper=pending.g.duplicate(true);tamper.directExposure.active.actions=["seal","attack"]
 ck(not pending.stage_portable_record(JSON.stringify({"native_version":1,"case":tamper}).to_utf8_buffer()).ok,"malformed action log rejected")
 tamper=pending.g.duplicate(true);tamper.x=9;tamper.y=6
 ck(not pending.stage_portable_record(JSON.stringify({"native_version":1,"case":tamper}).to_utf8_buffer()).ok,"remote saved ritual rejected")
 var old=at_phone();old.g.erase("directExposure")
 var migrated=State.new();var legacy_path="user://direct-legacy.json";var file=FileAccess.open(legacy_path,FileAccess.WRITE);file.store_string(JSON.stringify({"native_version":1,"case":old.g}));file.close()
 ck(migrated.load_case(legacy_path) and not migrated.direct_exposure_active(),"legacy record migrates without changing party")
 print("DIRECT EXPOSURE FAILURES ",failures);quit(1 if failures else 0)
