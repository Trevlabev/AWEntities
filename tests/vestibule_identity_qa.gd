extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,label:String):
	if ok:print("PASS "+label)
	else:failures+=1;push_error("FAIL "+label)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	ck(s.choose("AWE-001"),"starter admitted")
	var lead=s.g.party[0].specimen_id
	ck(s.g.vestibule.next==2 and not s.unit("AWE-001").has("specimen_id"),"enemy/preview templates consume no specimen ID")
	for id in ["AWE-004","AWE-007","AWE-010","AWE-013","AWE-022"]:s.g.party.append(s.owned_unit(id))
	s.begin_battle("AWE-001","wild","QA",false)
	var result=s.action("bind","Standard",0.0)
	ck(result.get("bound",false) and result.bound_destination=="reserve" and s.g.reserve[0].id=="AWE-001" and s.g.reserve[0].specimen_id!=lead,"duplicate species receives separate specimen identity through real capture")
	var caught=s.g.reserve[0].specimen_id
	ck(result.bound_specimen_id==caught and State.Specimens.valid(s.g),"capture receipt and roster identity agree")
	ck(s.exchange_partner(0,0) and s.g.party[0].specimen_id==caught and s.g.reserve[0].specimen_id==lead,"canonical exchange transfers individual without copying")
	s.g.party[0].level=8
	ck(s.manifest_partner(0).ok and s.g.party[0].specimen_id==caught,"manifestation preserves identity")
	var path="user://vestibule-identity-"+str(Time.get_ticks_usec())+".json"
	var legacy=s.g.duplicate(true);legacy.erase("vestibule");legacy.erase("xpShare")
	for u in legacy.party+legacy.reserve:u.erase("specimen_id");u.erase("ics")
	var old=JSON.stringify({"native_version":1,"case":legacy});var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(old);f.close()
	var loaded=State.new();ck(loaded.load_case(path),"legacy save migrates")
	ck(loaded.g.party[0].id==s.g.party[0].id and loaded.g.party[0].xp==s.g.party[0].xp and loaded.g.reserve[0].hp==s.g.reserve[0].hp,"migration preserves species and growth")
	ck(State.Specimens.valid(loaded.g) and loaded.save_case(path) and FileAccess.get_file_as_string(path+".pre-vestibule")==old,"migration preserves exact old save")
	var second=State.new();var loaded_again=second.load_case(path)
	ck(loaded_again and second.g.party==loaded.g.party and second.g.reserve==loaded.g.reserve and second.g.vestibule==loaded.g.vestibule,"repeat restore preserves individual IDs")
	var corrupt=loaded.g.duplicate(true);corrupt.reserve[0].specimen_id=corrupt.party[0].specimen_id
	var staged=loaded.stage_portable_record(JSON.stringify({"native_version":1,"case":corrupt}).to_utf8_buffer())
	ck(not staged.ok and State.Specimens.valid(loaded.g),"malformed duplicate identity rejected before mutation")
	var before=loaded.g.duplicate(true);loaded.g.vestibule.next=1
	ck(not loaded.save_case(path),"invalid sequence refuses save")
	loaded.g=before
	print("VESTIBULE IDENTITY FAILURES ",failures);quit(1 if failures else 0)
