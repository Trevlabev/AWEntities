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
	s.action("move","Disrupt")
	check(b.suppressed and s.protocol_ready() and Rules.timer(b,"suppression")<=1,"suppression records durable proof with temporary benefit")
	s.action("move","Observe");check(s.protocol_ready() and Rules.timer(b,"suppression")==0,"suppression expires without erasing containment evidence")
	# Forecast never mutates PP or timers; mark boosts exactly one following damaging move.
	s.g.battle=null;s.g.party[0].moves.append("Chromatic Sweep");s.begin_battle("AWE-125","wild","Standard Environment",false);b=s.g.battle
	b.enemy.maxHp=300;b.enemy.hp=300
	var old=b.duplicate(true);s.enemy_intent();s.move_details("Chromatic Sweep");check(b==old,"read-only forecast and technique preview cannot mutate combat")
	s.action("move","Chromatic Sweep");check(Rules.timer(b,"mark")==1,"mark is prepared for next damaging technique")
	var hit=s.move_details("Strike").damage;var plain=Rules.damage(s.data,s.g.party[0],b.enemy,s.data.moves.Strike,b.field).amount
	check(hit>=plain,"mark bonus is reflected in preview before commitment")
	s.action("move","Strike");check(Rules.timer(b,"mark")==0,"strike consumes mark")
	# True enemy-specific draining technique and PP; projected name is authoritative.
	s.g.battle=null;s.begin_battle("AWE-013","wild","Mycelial Network",false);b=s.g.battle;b.enemy.hp-=5
	var plan=s.enemy_intent();check(plan.move=="Hyphal Touch","environmental entity selects its own draining technique")
	r=s.action("move","Observe");check(r.enemy_move==plan.move and r.enemy_healed>0 and b.enemy.pp[plan.move]==s.data.moves[plan.move].pp-1,"actual drain restores opposing HP and consumes PP")
	# New save restores active combat status; old save compatibility tested separately.
	b.status.player_suppression=2;var path="user://resonance-battle.json";check(s.save_case(path),"active encounter saved")
	var restored=State.new();check(restored.load_case(path) and restored.g.battle.enemy.id==b.enemy.id and Rules.timer(restored.g.battle,"player_suppression")==2 and restored.enemy_intent().move==s.enemy_intent().move,"restore preserves active condition timers and forecast")
	print("RESONANCE BATTLE FAILURES ",failures);quit(1 if failures else 0)
