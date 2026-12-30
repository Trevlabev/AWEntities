extends SceneTree
const State=preload("res://scripts/State.gd")
const FEED="user://conduit-qa-feed.json"
const PREFS="user://conduit-qa-preferences.cfg"
const SAVE="user://conduit-qa-case.json"
const BAD_SAVE="user://missing-directory/conduit-qa-case.json"
var failures=0
var checks=0
var evidence=[]
func ck(ok:bool,msg:String):
	if ok:checks+=1;print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
	var route=s.route(target)
	if route.is_empty():ck(false,"route "+str(target)+" "+s.g.map);return false
	for d in route.steps:
		if not s.step(d.x,d.y):ck(false,"step "+s.g.map);return false
	return true
func look(s,id:String)->Dictionary:
	for p in s.map_data().points:
		if p.id==id:
			if go(s,Vector2i(p.x,p.y)):return s.interact(id)
			break
	ck(false,"actual point "+id);return {}
func door(s,to:String):
	for d in s.map_data().doors:
		if d.to==to:
			ck(go(s,Vector2i(d.x,d.y)) and s.g.map==to,"actual doorway "+to);return
	ck(false,"door "+to)
func fight(s):
	for i in range(35):
		if s.g.battle==null:return
		var p=s.g.party[int(s.g.active)]
		var options=s.battle_techniques(p).filter(func(n):return s.data.moves[n].get("power",0)>0 and s.move_details(n).allowed)
		if options.is_empty():break
		options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
		var r=s.action("move",options[0])
		if not r.get("ok",false):break
func snap()->Dictionary:
	var q=JSON.parse_string(FileAccess.get_file_as_string(FEED))
	return q if q is Dictionary else {}
func record(label:String):
	var q=snap()
	if not q.is_empty():evidence.append({"phase":label,"snapshot":q})
func has_kind(kind:String,entity:Variant=null,sid:Variant=null)->bool:
	return snap().get("events",[]).any(func(e):return e.kind==kind and (entity==null or e.entityId==entity) and (sid==null or e.instanceId==sid))
func attach(s):
	s.conduit=State.Conduit.new(FEED,PREFS);s.conduit_save_path=SAVE
func commit(s,label:String):
	var ok:bool=s.save_case(SAVE);ck(ok,"native save / "+label)
	if ok:record(label)
func cleanup():
	for path in [FEED,PREFS,SAVE,SAVE+".previous",SAVE+".pre-conduit",SAVE+".pre-portable-import",SAVE+".tmp","user://conduit-legacy.json","user://conduit-legacy.json.previous","user://conduit-legacy.json.pre-conduit"]:
		if FileAccess.file_exists(path):DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
func run():
	cleanup()
	var s=State.new();attach(s)
	ck(not s.conduit.enabled,"native sharing disabled by default")
	ck(s.save_case(SAVE) and not FileAccess.file_exists(FEED),"disabled native save does not export")
	ck(s.conduit.set_enabled(true),"explicit consent persisted")
	commit(s,"initial_silent")
	var q=snap();ck(q.get("protocol")=="conduit/1" and q.game=="awentities" and q.gameVersion==str(ProjectSettings.get_setting("application/config/version")) and q.catalogVersion=="0.116.0-alpha" and q.roster.is_empty() and q.events.is_empty() and q.sequence==0,"fresh baseline is silent and versioned")
	ck(q.keys().size()==11 and q.location==s.data.maps[s.g.map].name and not q.has("name") and not q.has("case"),"strict minimal projection with canonical location")
	var save_id=q.saveId;var session=q.sessionId
	var before_heartbeat=q.observedAt;await create_timer(.03).timeout;s.conduit.tick(1.1)
	ck(snap().sequence==q.sequence and snap().observedAt>=before_heartbeat and snap().events==q.events,"heartbeat preserves sequence and does not replay events")
	# Real Episode Zero progression through the native-authoritative APIs. No
	# injected player coordinates, XP, research, partner, clearance or flags.
	s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Private QA name").ok,"actual registration")
	look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"actual elevator")
	look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"actual grounded orientation")
	look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"June search filed")
	door(s,"lab");ck(s.complete_lab_intro(),"actual Compatibility introduction")
	commit(s,"before_starter")
	look(s,"starter4");ck(s.choose("AWE-004"),"actual first partner")
	ck(not has_kind("starter"),"unsaved starter mutation produces no feed event")
	var before_failed=s.g.conduit.duplicate(true);var feed_before=FileAccess.get_file_as_string(FEED)
	s.conduit_save_path=BAD_SAVE
	ck(not s.save_case(BAD_SAVE) and s.g.conduit==before_failed and FileAccess.get_file_as_string(FEED)==feed_before,"failed save neither emits event nor consumes durable receipt")
	s.conduit_save_path=SAVE
	commit(s,"starter")
	var chosen=str(s.g.party[0].specimen_id);var e=snap().events[0]
	ck(e.kind=="starter" and e.entityId=="AWE-004" and e.instanceId==chosen and snap().roster[0].slot==0,"starter event and authoritative individual placement")
	ck(snap().roster[0].hp==100,"native HP/max HP projected as actual 100% vitality")
	ck(s.g.conduit.lastEvents.has(e),"event receipt persisted in committed save")
	var seq=snap().sequence;var receipt=e.eventId
	s.conduit.tick(1.1);commit(s,"starter_heartbeat");ck(snap().sequence==seq and snap().events[0].eventId==receipt,"duplicate save and heartbeat retain event identity")
	look(s,"training")
	for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"actual lesson "+move)
	ck(s.action("calibrate","complete").get("training_calibrated",false),"actual supervised calibration")
	look(s,"heal");look(s,"rival");commit(s,"rival_battle")
	fight(s);ck(s.flag("rival") and s.g.battle==null,"actual evaluation victory")
	commit(s,"victory")
	ck(has_kind("battle_victory"),"victory uses exact native outcome, not battle disappearance")
	ck(snap().roster[0].hp==roundi(100.0*float(s.g.party[0].hp)/float(s.g.party[0].maxHp)),"committed battle HP projected from native health, not guessed")
	look(s,"rival");ck(s.resolve_rhea_motivation("help").ok,"character choice")
	door(s,"operations");ck(look(s,"deploy").pages.size()>=5,"actual first briefing");door(s,"road")
	look(s,"rhea-field");var point=s.map_data().points.filter(func(p):return p.id=="wild10")[0]
	ck(go(s,Vector2i(point.x,point.y)) and s.read_field_phenomenon("wild10").ok,"actual field phenomenon observation")
	look(s,"wild10");commit(s,"binding_encounter")
	ck(s.action("move","Reconcile").ok and s.bind_chance("Material")==1.0,"actual informed binding")
	var bound=s.action("bind","Material",.999);ck(bound.get("bound",false) and bound.bound_destination=="party","actual binding")
	var bound_sid=str(bound.bound_specimen_id);commit(s,"binding")
	ck(has_kind("binding","AWE-010",bound_sid) and snap().roster[1].instanceId==bound_sid and not has_kind("battle_victory"),"one binding event, no competing victory fanfare")
	ck(snap().saveId==save_id and snap().sessionId==session and FileAccess.get_file_as_string(FEED).find("Private QA name")==-1,"same session/save and no recruit name leakage")
	# Containment and party moves happen inside actual projected Interstice.
	var legal=false
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if s.projection_available():legal=true;break
		if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():s.step(d.x,d.y)
	legal=legal or s.projection_available()
	ck(legal and s.project_to_interstice().ok,"actual Interstice projection from field")
	commit(s,"realm")
	ck(has_kind("realm_transition") and snap().location==s.data.maps.interstice.name,"realm marker follows actual committed location")
	ck(s.deposit_partner(1),"actual containment deposit") 
	commit(s,"containment")
	ck(has_kind("containment","AWE-010",bound_sid) and snap().roster.any(func(row):return row.instanceId==bound_sid and row.placement=="containment" and row.slot==null),"containment placement remains same specimen")
	ck(s.exchange_partner(0,1),"actual return from containment")
	commit(s,"party_exchange")
	ck(has_kind("party_exchange","AWE-010",bound_sid) and snap().roster[1].slot==1,"party exchange exact slot and individual")
	ck(s.return_from_interstice().ok,"actual return from Interstice");commit(s,"realm_return")
	# Explicit disconnected and restored sessions cannot generate history.
	s.conduit.pause();ck(not FileAccess.file_exists(FEED),"session pause removes its feed")
	var restored=State.new();attach(restored);ck(restored.conduit.enabled and restored.load_case(SAVE),"persistent opt-in and native case restore")
	commit(restored,"restored_baseline")
	ck(snap().saveId==save_id and snap().sessionId!=session and snap().sequence==0 and snap().events.is_empty(),"restored session reconciles silently")
	ck(snap().roster.map(func(u):return u.instanceId)==[chosen,bound_sid],"restore preserves every individual")
	if OS.has_feature("linux") or OS.has_feature("macos"):
		ck(FileAccess.get_unix_permissions(FEED)==(FileAccess.UNIX_READ_OWNER|FileAccess.UNIX_WRITE_OWNER),"feed is private to the local OS account")
	# A second writer cannot displace a current fresh session or delete it on exit.
	var secondary=State.new();secondary.conduit=State.Conduit.new(FEED,PREFS);secondary.conduit_save_path="user://conduit-secondary-case.json"
	var active_feed=FileAccess.get_file_as_string(FEED)
	ck(secondary.save_case(secondary.conduit_save_path) and FileAccess.get_file_as_string(FEED)==active_feed,"another fresh publisher cannot replace current feed")
	secondary.conduit.pause();ck(FileAccess.get_file_as_string(FEED)==active_feed,"other process pause cannot remove active session")
	# A feed-path error is independent of the completed native save; the same
	# committed envelope becomes available on a subsequent permitted retry.
	var unavailable=State.new();unavailable.conduit=State.Conduit.new("user://missing-directory/conduit-feed.json",PREFS);unavailable.conduit_save_path="user://conduit-failfeed-case.json"
	ck(unavailable.save_case(unavailable.conduit_save_path) and FileAccess.file_exists(unavailable.conduit_save_path),"feed I/O failure never blocks or corrupts native save")
	var pending_session=str(unavailable.conduit.envelope.sessionId);var pending_seq=int(unavailable.conduit.envelope.sequence)
	unavailable.conduit.path="user://conduit-retry-feed.json";unavailable.conduit.tick(1.1)
	var retry=JSON.parse_string(FileAccess.get_file_as_string(unavailable.conduit.path))
	ck(retry is Dictionary and retry.sessionId==pending_session and retry.sequence==pending_seq and retry.events.is_empty(),"retry sends same committed session/sequence after feed failure")
	unavailable.conduit.pause()

	# Isolated repeated encounters exercise the real binding rules rather than
	# directly constructing owned records. No claim these spawns are authored.
	var extra_ids=[]
	for i in range(5):
		restored.recover()
		ck(restored.begin_battle("AWE-010","wild","Standard Environment",false,4),"controlled native duplicate encounter")
		var catch=restored.action("bind","Standard",0.0)
		ck(catch.get("bound",false),"real duplicate binding roll")
		if not catch.get("bound",false):continue
		extra_ids.append(catch.bound_specimen_id);commit(restored,"duplicate_%d"%i)
		ck(has_kind("binding","AWE-010",catch.bound_specimen_id),"distinct acquisition for each duplicate species")
	ck(extra_ids.size()==5 and restored.g.party.size()==6 and restored.g.reserve.size()==1 and snap().roster.size()==7,"full party automatically contains seventh specimen")
	if restored.g.reserve.size()==1:
		var reserve_id=str(restored.g.reserve[0].specimen_id)
		ck(snap().roster.any(func(row):return row.instanceId==reserve_id and row.placement=="containment"),"seventh specimen remains contained, same identity")
		ck(restored.exchange_partner(0,0),"actual full-party swap");commit(restored,"full_party_swap")
		ck(has_kind("containment","AWE-004",chosen) and has_kind("party_exchange","AWE-010",reserve_id),"atomic full-party exchange emits both committed placements")
		ck(snap().roster.size()==7 and snap().roster.map(func(u):return u.instanceId).count(reserve_id)==1,"full-party swap neither duplicates nor drops specimens")

	# Actual old case exports migrate while preserving the old case bytes.
	var old_record=restored.g.duplicate(true);old_record.erase("conduit")
	var old_path="user://conduit-legacy.json";var old_bytes=JSON.stringify({"native_version":1,"case":old_record})
	var old_file=FileAccess.open(old_path,FileAccess.WRITE);old_file.store_string(old_bytes);old_file.close()
	var migrated=State.new();ck(migrated.load_case(old_path) and migrated.save_case(old_path) and FileAccess.get_file_as_string(old_path+".pre-conduit")==old_bytes,"legacy save migration preserves original bytes and roster")
	var reopened=State.new();ck(reopened.load_case(old_path) and reopened.g.conduit.saveId==migrated.g.conduit.saveId and reopened.g.party==migrated.g.party,"first upgraded save ID is persisted")
	var malformed=restored.g.duplicate(true);malformed.conduit.saveId="invalid";ck(not restored.stage_portable_record(JSON.stringify({"native_version":1,"case":malformed}).to_utf8_buffer()).ok,"malformed telemetry metadata fails closed")
	# Switching to imported save retains imported individual IDs but is silent.
	var import_result=restored.stage_portable_record(migrated.portable_record())
	ck(import_result.ok and restored.commit_portable_record(import_result,SAVE),"actual portable record import")
	ck(snap().saveId==migrated.g.conduit.saveId and snap().events.is_empty() and snap().sequence==0,"different imported case establishes silent session")
	# The prior full Episode Zero journey creates a game-earned evolution-ready
	# Motif record. Load through the real native loader; no direct XP edits.
	var earned_path="user://return-before-rupture.json"
	var evolved=State.new()
	restored.conduit.pause();attach(evolved)
	if not ck_ready(evolved,earned_path):
		print("CONDUIT EVOLUTION FIXTURE unavailable; run field-continuity-full-journey first.")
	else:
		commit(evolved,"earned_baseline");var old_id=str(evolved.g.party[0].id);var old_specimen=str(evolved.g.party[0].specimen_id)
		ck(evolved.manifest_partner(0).ok,"actual earned native evolution")
		commit(evolved,"evolution")
		var event_row=snap().events.filter(func(r):return r.kind=="evolution")
		ck(event_row.size()==1 and event_row[0].instanceId==old_specimen and event_row[0].previousEntityId==old_id and event_row[0].entityId==evolved.g.party[0].id,"evolution retains identity and original historical form")
		evolved.conduit.pause()
	# Qualified boss reveal and artifact ritual are sourced from actual
	# earned branch checkpoints, not guessed encounter flags or coordinates.
	var special=State.new();attach(special)
	ck(special.load_case("user://return-carrier-field-AWE-004.json"),"actual carrier decision fixture")
	commit(special,"boss_baseline")
	ck(special.start_carrier_combat().kind=="battle","actual Channel Zero combat admission")
	commit(special,"boss_reveal")
	ck(has_kind("boss_reveal","AWE-064") and not has_kind("binding"),"boss reveal cue only after committed encounter")
	var boss_seq=snap().sequence;commit(special,"boss_reveal_unchanged")
	ck(snap().sequence==boss_seq,"continued boss battle does not replay reveal")
	special.conduit.pause();ck(special.load_case("user://return-switch-offer.json"),"actual Return Switch fixture")
	commit(special,"ritual_baseline")
	ck(special.start_direct_exposure("lab:return-switch").ok,"actual return artifact procedure")
	ck(special.direct_exposure_action("withdraw").status=="withdrawn","actual ritual withdrawn")
	commit(special,"ritual_withdrawn")
	ck(not has_kind("artifact_ritual"),"withdrawn artifact has no success cue")
	ck(special.start_direct_exposure("lab:return-switch").ok,"restart actual artifact procedure")
	for action in ["inscribe","anchor","attune","seal"]:ck(special.direct_exposure_action(action).ok,"artifact action "+action)
	commit(special,"ritual_success")
	ck(has_kind("artifact_ritual") and not has_kind("binding"),"completed Return Switch emits only artifact ritual")
	var ritual_seq=snap().sequence;var ritual_id=snap().events[0].eventId
	ck(special.return_switch_action("prepare").ok,"verified independent return tether")
	commit(special,"ritual_prepared")
	ck(snap().sequence==ritual_seq and snap().events[0].eventId==ritual_id,"preparing already-bound switch does not create another ritual event")
	special.conduit.pause()
	# Disconnect preference must survive restart. No background data remains.
	ck(evolved.conduit.set_enabled(false) and not FileAccess.file_exists(FEED),"explicit disconnect removes owned snapshot")
	var inactive=State.Conduit.new(FEED,PREFS);ck(not inactive.enabled,"disconnect preference durable")
	var output=FileAccess.open("user://conduit-qa-evidence.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(evidence,"  "));output.close()
	print("CONDUIT NATIVE QA: ",checks," PASS / ",failures," FAIL")
	quit(1 if failures else 0)
func ck_ready(s,path:String)->bool:
	var ok=s.load_case(path) and s.manifestation_details(0).ready
	ck(ok,"actual full-journey evolution-ready record loaded")
	return ok
