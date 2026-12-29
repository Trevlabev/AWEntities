extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-001")
	for id in ["AWE-004","AWE-007","AWE-010"]:s.g.party.append(s.owned_unit(id))
	s.g.reserve.append(s.owned_unit("AWE-001"));s.g.party[3].hp=0
	var initial=s.g.party[0].specimen_id
	s.begin_battle("AWE-001","wild","QA",false)
	ck(s.g.battle.xp_members.size()==4 and s.g.battle.xp_participants==[initial],"encounter snapshots preexisting members and participant")
	ck(not s.set_xp_share(false),"cannot change sharing during encounter")
	s.action("switch","1")
	var path="user://xp-share-"+str(Time.get_ticks_usec())+".json"
	ck(s.save_case(path),"active battle saved")
	var r=State.new();ck(r.load_case(path),"active battle restored")
	ck(r.g.battle.xp_participants.size()==2 and r.g.active==1,"participant IDs survive restoration")
	var result=r.action("bind","Standard",0.0)
	ck(result.get("bound",false) and result.xp==5,"real binding resolves")
	ck(r.g.party[0].xp==5 and r.g.party[1].xp==5 and r.g.party[2].xp==2 and r.g.party[3].xp==0 and r.g.party[4].xp==0 and r.g.reserve[0].xp==0,"full participant, half bench, no fainted / captured / reserve XP")
	ck(result.team_xp.size()==2 and r.action("move","Strike").ok==false,"one terminal award and no duplicate victory")
	ck(r.set_xp_share(false),"off preference available")
	r.begin_battle("AWE-001","wild","QA",false);var pre=int(r.g.party[1].xp)
	r.action("bind","Standard",0.0)
	ck(r.g.party[1].xp==pre,"disabled sharing gives finisher only")
	var legacy=r.g.duplicate(true);legacy.erase("xpShare");var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":legacy}));f.close()
	var restored=State.new();ck(restored.load_case(path) and not restored.g.xpShare,"old saves default off")
	print("ECOLOGY XP FAILURES ",failures);quit(1 if failures else 0)
