extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg:String):
	if v:print("PASS "+msg)
	else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func near(s,id):
	for p in s.map_data().points:
		if p.id==id:s.g.x=int(p.x)-1;s.g.y=int(p.y);return
func ready(s):
	s.choose("AWE-004");s.g.flags.deployed=true;s.evidence("clerk");s.evidence("register");s.evidence("broadcast");s.visit("thirteen");near(s,"occupant");s.interact("occupant")
func findings(s):
	s.g.observations.append_array(["story-guest-four-card","story-guest-four-case","story-guest-eight-tape","story-guest-eight-screen","story-guest-twelve-bird","story-guest-twelve-meal"])
	s.g.attachmentTrial="filed";s.g.recordingTrial={"stage":"filed","stimulus":"silence"};s.g.antechamber="filed"
func run():
	var s=State.new();ready(s)
	ck(s.case_findings().filter(func(f):return f.filed).is_empty(),"no fabricated findings")
	near(s,"benediction");var intro=s.interact("benediction")
	ck(intro.kind=="battle" and intro.pages.size()>=5,"staged approach to carrier")
	ck(not s.carrier_protocol().ready,"no evidence shortcut")
	s.g.battle=null;findings(s)
	near(s,"benediction");intro=s.interact("benediction")
	ck(s.case_findings().filter(func(f):return f.filed).size()==3,"three independent experiments admitted")
	var b=s.g.battle
	b.turn=1;ck(s.enemy_intent().kind=="ward","preservation phase announces actual protective ward")
	b.enemy.hp=25;var r=s.action("move","Strike");ck(r.phase_shift and b.phase==2,"real pressure shifts phase")
	ck(not s.carrier_protocol().ready,"evidence alone insufficient")
	b.observed=true;b.synced=true
	ck(s.carrier_protocol().ready,"understanding and resonance enable directed separation")
	r=s.action("carrier","separate")
	ck(r.won and r.evidence_resolution and s.flag("boss") and s.g.battle==null,"evidence protocol resolves carrier without HP depletion")
	ck(not s.action("carrier","separate").ok,"no duplicate reward")
	for choice in ["secure","monitor","protect"]:
		var x=State.new();ready(x);x.g.flags.boss=true;near(x,"resolve");var options=x.interact("resolve")
		ck(options.kind=="resolve" and options.options.size()==3,"three honest resolution paths")
		ck(x.resolve(choice) and x.g.decision==choice,"actual outcome "+choice)
		ck(not x.resolve(choice),"one-time result")
		near(x,"occupant");var after=x.interact("occupant")
		ck(after.pages.any(func(p):return p.text.to_lower().contains("tomorrow") or p.text.to_lower().contains("choice")),"outcome-specific human aftermath")
		x.visit("operations");near(x,"certify");var cert=x.interact("certify")
		ck(x.g.completed and cert.pages.size()>=3,"real certification")
		near(x,"rhea-closing");var closing=x.interact("rhea-closing")
		ck(closing.kind=="closingChoice","Rhea's final scene available after certification")
		ck(x.resolve_closing("figured").ok and x.g.closingChoice=="figured","final rival choice persists")
		ck(not x.resolve_closing("wrong").ok,"no repeated decision")
		var path="user://climax-"+choice+".json";ck(x.save_case(path) and State.new().load_case(path),"ending save/reopen")
	quit(1 if fails else 0)
