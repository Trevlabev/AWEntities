extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	for row in [["AWE-001","AWE-002","AWE-003","Shared Signal","Feedback Loop","sp"],["AWE-004","AWE-005","AWE-006","Pattern Lock","Resonant Lattice","res"],["AWE-007","AWE-008","AWE-009","Aperture","Impossible Angle","atk"]]:
		var s=State.new();s.choose(row[0]);var u=s.g.party[0];var base=s.partner_stats(u)
		check(not u.moves.has(row[3]) and not s.manifestation_details(0).ready,"starter begins with bounded techniques "+row[0])
		u.xp=13;s.begin_battle("AWE-010","wild","Harmonic Chamber",false);var e=s.g.battle.enemy;e.hp=1
		var result=s.action("move","Strike")
		check(result.won and result.level_after==6 and result.learned.has(row[3]) and u.moves.has(row[3]),"first signature technique learned by actual victory "+row[0])
		check(s.partner_stats(u)[row[5]]>base[row[5]],"specialized stat increases "+row[0])
		var sid=u.specimen_id;u.pp[row[3]]=2
		var old=u.duplicate(true);check(not s.manifest_partner(0).ok and old==u,"premature manifestation leaves exact state")
		u.level=8;u.xp=13;var max_before=u.maxHp;var hp_before=u.hp
		check(s.manifestation_details(0).ready,"first manifestation available at level eight")
		var manifest=s.manifest_partner(0)
		check(manifest.ok and u.id==row[1] and u.level==8 and u.xp==13 and u.specimen_id==sid and u.hp==clampi(roundi(float(hp_before)*float(u.maxHp)/float(max_before)),1,int(u.maxHp)) and u.maxHp>max_before and u.pp[row[3]]==2,"manifestation preserves identity, growth, proportional injury and PP")
		check(u.moves.has(row[4]) and int(s.g.research[row[1]].level)>0,"manifestation teaches existing specialized move and records research")
		check(not s.manifest_partner(0).ok,"cannot skip directly to final form")
		u.level=14;s.begin_battle("AWE-010","wild","Harmonic Chamber",false)
		check(not s.manifest_partner(0).ok,"no manifestation during battle")
		s.g.battle=null;check(s.manifest_partner(0).ok and u.id==row[2] and not s.manifestation_details(0).ready,"final manifestation bounded to family")
		var path="user://resonance-progression-"+str(row[0])+".json";check(s.save_case(path),"save evolved partner")
		var r=State.new();check(r.load_case(path) and r.g.party[0]==s.g.party[0],"restoration retains earned techniques and exact progressed unit")
	var legacy=State.new();legacy.choose("AWE-001");legacy.g.party[0].level=8;legacy.g.party[0].maxHp+=6;legacy.g.party[0].hp=31;legacy.g.party[0].pp.Pulse=3
	legacy.g.erase("progressionSchema")
	var old_path="user://resonance-legacy-"+str(Time.get_ticks_usec())+".json";var old_bytes=JSON.stringify({"native_version":1,"case":legacy.g})
	var f=FileAccess.open(old_path,FileAccess.WRITE);f.store_string(old_bytes);f.close()
	var migrated=State.new();check(migrated.load_case(old_path) and migrated.g.party[0].moves.has("Shared Signal") and migrated.g.party[0].hp==31 and migrated.g.party[0].pp.Pulse==3,"legacy starter gains earned technique without modifying injury or PP")
	check(migrated.save_case(old_path) and FileAccess.get_file_as_string(old_path+".pre-resonance")==old_bytes,"migration preserves exact rollback save")
	print("RESONANCE PROGRESSION FAILURES ",failures);quit(1 if failures else 0)
