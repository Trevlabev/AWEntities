extends SceneTree
const State=preload("res://scripts/State.gd")
const Signature=preload("res://scripts/SignatureTechniqueField.gd")
const EXPECTED={
	"AWE-010":"Chromatic Sweep","AWE-013":"Hyphal Touch","AWE-022":"Hinge Lock","AWE-028":"Umbra Bite",
	"AWE-037":"Dead Air","AWE-061":"Object Shift","AWE-063":"Dead Air","AWE-064":"Dead Air",
	"AWE-109":"Aperture","AWE-110":"Impossible Angle","AWE-125":"Quiet Ruin","AWE-129":"Doorway Slip"
}
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004")
	check(not s.g.party[0].moves.has("Pattern Lock"),"starter retains existing earned level-six milestone")
	for id in EXPECTED:
		var u=s.unit(id,4);var name=EXPECTED[id]
		check(u.moves.count(name)==1,"existing phenomenon technique usable by partner "+id+" / "+name)
		check(Signature.TECHNIQUES.has(name),"individual authored choreography exists: "+name)
		check(not s.data.units[id].moves.has(name),"original generic source unit remains unchanged")
		check(State.Progression.reconcile(s.data,u).is_empty(),"reconciliation is idempotent for "+id)
	check(s.unit("AWE-011",4).moves==s.data.units["AWE-011"].moves,"unassigned entity is not given invented technique")
	# Actual containment of a wild entity and follow-up active partner action.
	s.begin_battle("AWE-013","wild","Mycelial Network",false)
	s.action("move","Scan Field")
	var caught=s.action("bind","Standard",0.0)
	check(caught.get("bound",false) and caught.get("bound_signature","")=="Hyphal Touch","capture receipt reports the new partner's actual original signature")
	check(s.g.party.size()==2 and s.set_field_lead(1) and s.g.party[0].id=="AWE-013","actual bound partner becomes field lead")
	var p=s.g.party[0];p.hp=maxi(1,int(p.maxHp)-7)
	s.begin_battle("AWE-010","wild","Standard Environment",false)
	var b=s.g.battle;var before_hp=int(p.hp);var before_foe=int(b.enemy.hp)
	var preview=s.move_details("Hyphal Touch")
	check(preview.allowed and preview.damage>0,"owned signature has actionable preview")
	var r=s.action("move","Hyphal Touch")
	check(r.ok and abs(int(r.get("player_damage",0))-mini(before_foe,preview.damage))==0,"committed unique move agrees with preview")
	var healed=mini(int(p.maxHp)-before_hp,maxi(1,roundi(int(r.get("player_damage",0))*.4)))
	check(r.get("player_healed",-1)==healed and r.get("player_hp_after_player",-1)==before_hp+healed,"drain reports true healing before opposing turn")
	check(int(p.pp.get("Hyphal Touch",-1))==s.data.moves["Hyphal Touch"].pp-1,"signature spends exactly one PP")
	# Genuine committed first action by one partner does not seed another's
	# repeat bonus, even if both share the same generic attack.
	var t=State.new();t.choose("AWE-004");t.g.party.append(t.owned_unit("AWE-001"))
	for u in t.g.party:u.hp=100;u.maxHp=100
	t.begin_battle("AWE-013","wild","Mycelial Network",false);t.g.battle.enemy.hp=200;t.g.battle.enemy.maxHp=200
	t.action("move","Strike");t.action("switch","1")
	var tb=t.g.battle;var now=t.g.party[1]
	check(tb.last=="" and not tb.recent_repeat,"switch terminates previous partner's consecutive technique history")
	var plain=State.Rules.damage(t.data,now,tb.enemy,t.data.moves.Strike,tb.field).amount
	check(t.move_details("Strike").damage==plain,"new Echo Colony partner has no inherited repeat bonus")
	t.action("move","Strike")
	check(not tb.repeat and not tb.recent_repeat,"different partners do not establish consecutive recursion")
	t.action("move","Strike")
	check(tb.repeat and tb.recent_repeat,"actual same-partner consecutive repeat still works")
	t.g.party[1].hp=40
	t.action("item","salve")
	check(tb.last=="" and not tb.recent_repeat and tb.repeat,"item ends consecutive technique chain but preserves research evidence")
	var forced=State.new();forced.choose("AWE-004");forced.g.party.append(forced.owned_unit("AWE-001"));forced.g.party[0].hp=1
	forced.begin_battle("AWE-013","wild","Mycelial Network",false)
	var f_b=forced.g.battle;forced.action("move","Strike")
	check(forced.g.battle!=null and forced.g.active==1 and f_b.last=="" and not f_b.recent_repeat,"fainted partner cannot transmit technique chain to replacement")
	# Existing 0.20 save without the unlocked signature: no lost identity, PP,
	# injury, level, experience or roster ordering, and original bytes backed up.
	var old=State.new();old.choose("AWE-004");old.g.party.append(old.owned_unit("AWE-013"))
	var legacy=old.g.party[1];legacy.moves.erase("Hyphal Touch");legacy.hp=13;legacy.level=7;legacy.xp=9;legacy.pp.Strike=2
	old.g.progressionSchema=1
	var path="user://partner-signature-legacy-"+str(Time.get_ticks_usec())+".json"
	var f=FileAccess.open(path,FileAccess.WRITE);var raw=old.portable_record().get_string_from_utf8();f.store_string(raw);f.close()
	var restored=State.new();check(restored.load_case(path),"older intact case imports")
	var u=restored.g.party[1]
	check(u.id=="AWE-013" and u.level==7 and u.hp==13 and u.xp==9 and u.pp.Strike==2 and u.moves.count("Hyphal Touch")==1,"legacy receives signature without resetting progression")
	check(restored.save_case(path) and FileAccess.get_file_as_string(path+".pre-partner-signatures")==raw,"original older save retained exactly")
	var twice=State.new();check(twice.load_case(path) and twice.g.party==restored.g.party,"restoration cannot duplicate signature or change roster")
	print("PARTNER SIGNATURE FAILURES ",failures);quit(1 if failures else 0)
