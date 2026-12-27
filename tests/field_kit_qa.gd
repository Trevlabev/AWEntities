extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new()
	check(s.g.supplies=={"salve":2,"cell":1,"buffer":1},"one-time initial field kit")
	check(s.choose("AWE-004"),"starter selected")
	var p=s.g.party[0];var old=s.g.supplies.duplicate(true)
	check(not s.use_supply("salve",0).ok and s.g.supplies==old,"full-health item not spent")
	p.hp-=8
	check(s.use_supply("salve",0).ok and p.hp==p.maxHp and s.g.supplies.salve==1,"field treatment heals and consumes once")
	check(not s.use_supply("buffer",0).ok and s.g.supplies.buffer==1,"battle-only item refused outside encounter")
	p.pp.Tessellate=3
	check(s.use_supply("cell",0).ok and p.pp.Tessellate==8 and s.g.supplies.cell==0,"finite PP refill")
	s.g.credits=30
	check(not s.requisition("salve"),"requisition restricted to actual nearby supply station")
	s.g.flags.orientation=true;s.visit("operations")
	var station=s.map_data().points.filter(func(v):return v.id=="heal")[0]
	s.g.x=station.x;s.g.y=station.y
	check(s.requisition("salve") and s.g.credits==22 and s.g.supplies.salve==2,"requisition spends actual earned credits")
	s.g.credits=0
	check(not s.requisition("salve") and s.g.supplies.salve==2,"insufficient credits leaves kit unchanged")
	s.g.credits=22
	s.recover();check(s.g.supplies.salve==2,"recovery never refills consumables")
	s.begin_battle("AWE-037","wild","Broadcast Interference",false)
	var t=s.g.battle.turn
	check(not s.action("item","unknown").ok and s.g.battle.turn==t,"invalid item spends no turn")
	check(s.action("item","buffer").ok and s.g.battle.turn==t+1 and s.g.supplies.buffer==0,"buffer commits exactly one enemy turn")
	check(not s.action("item","buffer").ok and s.g.battle.turn==t+1,"depleted item rejects without turn")
	var path="user://field-kit-qa-"+str(Time.get_ticks_usec())+".json"
	check(s.save_case(path),"new kit saved")
	var other=State.new()
	check(other.load_case(path) and other.g.supplies==s.g.supplies and other.g.credits==22,"inventory and credits survive restore")
	var bad=s.g.duplicate(true);bad.supplies.salve=-1
	var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	check(not other.load_case(path),"negative consumables rejected")
	bad=s.g.duplicate(true);bad.erase("supplies")
	f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	var original=FileAccess.get_file_as_bytes(path)
	check(other.load_case(path) and other.g.supplies=={"salve":2,"cell":1,"buffer":1},"legacy save gets one-time kit")
	check(other.save_case(path) and FileAccess.get_file_as_bytes(path+".pre-field-kit")==original,"legacy rollback is byte-identical")
	other.g.supplies.salve=0
	check(other.save_case(path) and other.load_case(path) and other.g.supplies.salve==0,"reloading cannot replenish a consumed kit")
	check(FileAccess.get_file_as_bytes(path+".pre-field-kit")==original,"subsequent saves preserve exact rollback")
	check(other.main_assignment().title!="","real main quest objective")
	other.visit("clearing");other.g.flags.deadAirAccepted=true
	var q=other.quest_details("deadAir")
	check(q.status=="active" and q.location.contains("Logging Cut") and q.requirements.size()>0,"quest shows actual location and progress")
	print("FIELD KIT QA FAILURES ",failures);quit(1 if failures else 0)
