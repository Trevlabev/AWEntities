extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
var checks=0
func ck(ok:bool,msg:String):
	if ok:checks+=1;print("PASS "+msg)
	else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
	var route=s.route(target)
	if route.is_empty():ck(false,"route "+str(target)+" "+s.g.map);return false
	for d in route.steps:
		if not s.step(d.x,d.y):ck(false,"committed step "+s.g.map);return false
	return true
func look(s,id:String)->Dictionary:
	for p in s.map_data().points:
		if p.id==id:
			if go(s,Vector2i(p.x,p.y)):return s.interact(id)
			break
	ck(false,"point "+id);return {}
func door(s,to:String):
	for d in s.map_data().doors:
		if d.to==to:
			ck(go(s,Vector2i(d.x,d.y)) and s.g.map==to,"actual doorway "+to);return
	ck(false,"door "+to)
func attack(s)->Dictionary:
	var p=s.g.party[int(s.g.active)]
	var options=p.moves.filter(func(n):return s.data.moves[n].get("power",0)>0 and p.pp.get(n,s.data.moves[n].pp)>0)
	if options.is_empty():return {}
	options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
	return s.action("move",options[0])
func fight(s,kind:String)->bool:
	for i in range(35):
		if s.g.battle==null:break
		var r=attack(s)
		if r.is_empty() or not r.get("ok",false):break
	ck(s.flag(kind) and s.g.battle==null,"actual "+kind+" victory")
	return s.flag(kind)
func run():
	for entry in [["AWE-001","starter1","secure"],["AWE-004","starter4","monitor"],["AWE-007","starter7","protect"]]:
		var s=State.new();s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
		look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal")
		look(s,entry[1]);ck(s.choose(entry[0]),"voluntary partner "+entry[0]);look(s,"training");if not fight(s,"training"):continue
		look(s,"heal");look(s,"rival");if not fight(s,"rival"):continue
		door(s,"operations");ck(look(s,"deploy").pages.size()>=5,"actual first briefing");door(s,"road");door(s,"motel")
		look(s,"clerk");look(s,"registerClue");door(s,"hall");look(s,"broadcastClue")
		door(s,"guest04");look(s,"story-guest-four-card");look(s,"story-guest-four-case");ck(s.place_attachment_card(),"place card");door(s,"hall");door(s,"guest04");look(s,"story-guest-four-card");ck(s.attachment_status()=="filed","real restoration finding");door(s,"hall")
		door(s,"guest08");look(s,"story-guest-eight-tape");look(s,"story-guest-eight-screen");ck(s.start_recording_trial("silence"),"recording test");look(s,"story-guest-eight-screen");look(s,"story-guest-eight-tape");ck(s.recording_status()=="filed","actual retained intention");door(s,"hall")
		door(s,"guest12");look(s,"story-guest-twelve-meal");look(s,"story-guest-twelve-bird");ck(s.open_antechamber("share"),"actual relationship threshold");look(s,"guest12-memory");ck(s.g.antechamber=="filed","shared refuge finding");door(s,"hall")
		look(s,"rhea-midpoint");ck(s.resolve_rhea_midpoint("uncertain").ok,"midpoint");ck(s.submit_case_theory("00-13","protective"),"file hypothesis")
		door(s,"thirteen");look(s,"occupant");look(s,"occupant");ck(s.choose_witness("private"),"actual witness consent")
		if entry[0]=="AWE-004":
			ck(s.save_case("user://convergence-climax-before.json"),"browser fixture after real journey")
		ck(look(s,"benediction").kind!="battle","fresh chapter requires guests to speak")
		for row in [["inez","letter"],["inez","future"],["cal","signal"],["cal","silence"]]:
			look(s,row[0]);ck(s.commit_witness_interview(row[0],row[1]).pages.size()>0,"guest statement "+str(row))
		var approach=look(s,"benediction")
		if approach.get("kind")=="carrierFieldOffer":ck(s.start_carrier_combat().get("kind")=="battle","explicit battle alternative remains available")
		for i in range(12):
			if s.g.battle==null or s.g.battle.phase==2:break
			attack(s)
		ck(s.g.battle!=null and s.g.battle.phase==2,"actual escalation")
		if s.g.battle==null or s.g.battle.phase!=2:continue
		# Both are explicit battle procedures and consume enemy turns.
		s.action("move","Observe")
		if s.g.battle!=null:s.action("move","Reconcile")
		ck(s.g.battle!=null and s.carrier_protocol().ready,"observed and synchronized through actual turns")
		if s.g.battle==null:continue
		if entry[0]=="AWE-004":ck(s.save_case("user://convergence-carrier-ready.json"),"real protocol-ready browser fixture")
		var result=s.action("carrier","separate")
		ck(result.get("evidence_resolution",false) and s.flag("boss") and s.g.battle==null,"actual non-destructive carrier separation")
		look(s,"resolve");ck(s.resolve(entry[2]),"select "+entry[2]);look(s,"occupant");door(s,"hall");door(s,"motel");look(s,"clerk");ck(s.acknowledge_liminal("mara"),"Mara receives news")
		look(s,"return-radio");ck(s.g.completed,"certified at motel");look(s,"return-radio");ck(s.resolve_closing("figured").ok,"closing choice");look(s,"return-radio");ck(s.acknowledge_liminal("hook") and s.g.map=="astral_approach","surviving signal ruptures to Astral")
		var file="user://definitive-"+entry[0]+".json";ck(s.save_case(file),"save");var restored=State.new();ck(restored.load_case(file) and restored.g.completed and restored.g.closingChoice=="figured" and restored.g.decision==entry[2] and restored.flag("carrierSeparated"),"restore actual ending")
	print("CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
