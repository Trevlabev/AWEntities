extends SceneTree
const State=preload("res://scripts/State.gd")
const Rules=preload("res://scripts/BattleRules.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.party[0].hp=200;s.g.party[0].maxHp=200
	s.begin_battle("AWE-037","wild","Broadcast Interference",false);var b=s.g.battle
	check(s.enemy_intent().kind=="charge","suppression opponent opens with its established charge")
	s.action("move","Guard")
	check(Rules.timer(b,"guard")==1 and b.guard and b.first_hits.is_empty(),"brace remains until an actual damaging response; charge is not first hit")
	var warned=s.enemy_intent();check(warned.kind=="surge" and warned.move=="Dead Air","named forecast matches specific wild surge")
	var pending=Rules.enemy_damage(s.data,b,s.g.party[0],0,warned.move,warned.kind);check(pending.first,"lattice protects first actual damaging response")
	var r=s.action("move","Observe")
	check(r.enemy_move==warned.move and r.enemy_damage==pending.amount and Rules.timer(b,"guard")==0 and b.first_hits==[0],"forecast and committed damage agree; guard consumed exactly once")
	var again=Rules.enemy_damage(s.data,b,s.g.party[0],0,"Pulse","attack");check(not again.first,"lattice cannot be reused on later turns")
	var rank=int(s.g.research["AWE-037"].level)
	var suppression=s.action("move","Disrupt")
	check(suppression.ok and b.suppressed and s.g.research["AWE-037"].proof.get("suppress",false) and Rules.timer(b,"suppression") in [1,2],"suppression records observed response with temporary benefit")
	for i in range(2):
		if Rules.timer(b,"suppression")>0:s.action("move","Observe")
	check(Rules.timer(b,"suppression")==0 and s.g.research["AWE-037"].proof.get("suppress",false) and int(s.g.research["AWE-037"].level)==rank,"suppression expires without forgetting evidence or farming research")
	# Forecast never mutates PP or timers; mark boosts exactly one following damaging move.
	s.g.battle=null
	var p=s.owned_unit("AWE-004",8);p.equipped_moves=["Strike","Index Target","Recursive Strike"];p.hp=200;p.maxHp=200;s.g.party=[p];s.g.active=0
	s.begin_battle("AWE-125","wild","Standard Environment",false);b=s.g.battle
	b.enemy.maxHp=300;b.enemy.hp=300
	var old=b.duplicate(true);s.enemy_intent();s.move_details("Index Target");check(b==old,"read-only forecast and technique preview cannot mutate combat")
	var marked=s.action("move","Index Target");check(marked.ok and p.pp["Index Target"]==7 and Rules.timer(b,"mark")==1,"equipped mark spends PP and prepares the next damaging technique")
	var hit=s.move_details("Strike").damage;var plain=Rules.damage(s.data,s.g.party[0],b.enemy,s.data.moves.Strike,b.field).amount
	check(hit>=plain,"mark bonus is reflected in preview before commitment")
	s.action("move","Strike");check(Rules.timer(b,"mark")==0,"strike consumes mark")
	# True enemy-specific draining technique and PP; projected name is authoritative.
	s.g.battle=null;s.begin_battle("AWE-013","wild","Mycelial Network",false);b=s.g.battle;b.enemy.hp-=5
	for name in s.enemy_legal_damaging(b):
		if name!="Hyphal Touch":b.enemy.pp[name]=0
	b.charging=true
	var plan=s.enemy_intent();check(plan.move=="Hyphal Touch","environmental entity selects its remaining legal draining technique")
	r=s.action("move","Observe");check(r.enemy_move==plan.move and r.enemy_healed>0 and b.enemy.pp[plan.move]==s.data.moves[plan.move].pp-1,"actual drain restores opposing HP and consumes PP")
	# New save restores active combat status; old save compatibility tested separately.
	b.status.player_suppression=2;var path="user://resonance-battle.json";check(s.save_case(path),"active encounter saved")
	var restored=State.new();check(restored.load_case(path) and restored.g.battle.enemy.id==b.enemy.id and Rules.timer(restored.g.battle,"player_suppression")==2 and restored.enemy_intent().move==s.enemy_intent().move,"restore preserves active condition timers and forecast")
	print("RESONANCE BATTLE FAILURES ",failures);quit(1 if failures else 0)
