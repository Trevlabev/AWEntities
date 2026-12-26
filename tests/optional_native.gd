extends SceneTree
const State=preload("res://scripts/State.gd")
var passes=0
var failed=false
func expect(ok:bool,label:String):
	if ok:passes+=1;print("PASS: "+label)
	else:failed=true;push_error("FAIL: "+label)
func go(s,target:Vector2i):
	var r=s.route(target)
	if r.is_empty():expect(false,"reachable "+str(target));return
	for v in r.steps:
		if not s.step(v.x,v.y):expect(false,"legal route step");return
func interact_at(s,id:String)->Dictionary:
	for p in s.map_data().points:
		if p.id==id:
			go(s,Vector2i(p.x,p.y));return s.interact(id)
	expect(false,"existing point "+id);return {}
func _initialize():
	var s=State.new()
	if not s.data.has("cases"):
		expect(false,"canonical eight case definitions exported");quit(1);return
	expect(s.data.cases.size()==8,"eight original optional cases")
	for k in s.data.cases:
		s.new_case();s.choose("AWE-004")
		var q=s.data.cases[k]
		var site=""
		for map in s.data.maps:
			for p in s.data.maps[map].points:
				if p.id=="quest-"+k:site=map
		s.visit(site);s.g.x=2;s.g.y=6
		expect(s.quest_status(k)=="unassigned","unassigned "+k)
		interact_at(s,"quest-"+k);expect(s.quest_status(k)=="active","accept "+k)
		# Controlled fixture of actual battle research; separate real combat checks below.
		s.learn(q.entity,2,q.get("bound",false))
		var required=s.case_proof(k)
		if not required.is_empty():
			expect(s.quest_status(k)=="active","proof required "+k);s.g.research[q.entity].proof[required]=true
		expect(s.quest_status(k)=="ready","proof makes ready "+k)
		var before=int(s.g.credits);var anchors=int(s.g.anchors[q.anchor]);interact_at(s,"quest-"+k)
		expect(s.quest_status(k)=="complete" and s.g.credits==before+q.reward and s.g.anchors[q.anchor]==anchors+2,"single reward "+k)
		interact_at(s,"quest-"+k);expect(s.g.credits==before+q.reward,"no duplicate "+k)
	s.new_case();s.choose("AWE-004");s.begin_battle("AWE-039","wild","Broadcast Interference",false)
	s.action("move","Observe");s.action("move","Observe");s.action("move","Disrupt")
	expect(s.g.research["AWE-039"].level>=2 and s.g.research["AWE-039"].proof.suppress,"actual combat produces case proof")
	s.new_case();s.choose("AWE-004");s.visit("relay");s.g.x=2;s.g.y=6
	expect(s.relay_status().state=="unread","array starts locked")
	interact_at(s,"relay-calibration");expect(s.relay_status().state=="active","read console")
	for id in ["relay-tuner-a","relay-tuner-b","relay-tuner-c"]:
		interact_at(s,id);expect(s.tune_relay(id,true),"partner assisted phase "+id)
	expect(s.relay_status().state=="aligned","array solved by lawful actions")
	interact_at(s,"relay-calibration");expect(s.relay_status().state=="complete" and s.g.credits==25,"array exact reward")
	interact_at(s,"relay-calibration");expect(s.g.credits==25,"array no duplicate")
	s.new_case();s.choose("AWE-004");s.visit("archive");s.g.x=2;s.g.y=6;interact_at(s,"annexScanner")
	expect(not s.flag("annexAccess"),"non-compatible partner cannot open")
	s.learn("AWE-024",2);s.g.research["AWE-024"].proof.observe=true
	interact_at(s,"annexScanner");expect(s.flag("annexAccess"),"documented threshold opens")
	var door={}
	for d in s.map_data().doors:
		if d.to=="annex":door=d
	go(s,Vector2i(door.x,door.y));expect(s.g.map=="annex","actual annex portal")
	interact_at(s,"annexInscription");expect(s.flag("annexInscription"),"read seal instruction")
	go(s,Vector2i(7,8));expect(s.g.annexProgress==0,"wrong seal resets")
	for p in s.data.annexPlates:go(s,Vector2i(p.x,p.y))
	expect(s.flag("annexSolved") and s.g.annexProgress==3,"three ordered plates")
	interact_at(s,"annexWitness");expect(s.flag("annexWitness"),"actual witness")
	interact_at(s,"annexRecord");var before=int(s.g.credits);expect(s.resolve_annex("file"),"file record")
	expect(s.g.credits==before+40 and s.g.annexChoice=="file","correct verdict reward")
	expect(not s.resolve_annex("protect") and s.g.credits==before+40,"verdict cannot repeat")
	expect(s.save_case("user://optional-qa.json"),"save native extended case")
	var n=State.new();expect(n.load_case("user://optional-qa.json") and n.flag("annexRecorded") and n.g.annexChoice=="file","restore verified choice")
	print("OPTIONAL CHECKS: ",passes)
	quit(1 if failed else 0)
