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
func record_fixture(s,name:String):
	var dest=OS.get_environment("LIMINAL_FIXTURES")
	if not dest.is_empty():ck(s.save_case(dest+"/"+name+".json"),"saved actual fixture "+name)
func run():
	for entry in [["AWE-001","starter1","secure"],["AWE-004","starter4","protect"],["AWE-007","starter7","monitor"]]:
		var s=State.new();s.g.returnSpine=State.ReturnSpine.fresh(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
		look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal")
		look(s,entry[1]);ck(s.choose(entry[0]),"voluntary partner "+entry[0]);look(s,"training")
		for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"actual practice "+move)
		ck(s.action("calibrate","complete").get("training_calibrated",false),"nonviolent lesson")
		look(s,"heal");look(s,"rival");if not fight(s,"rival"):continue
		look(s,"rival");ck(s.resolve_rhea_motivation("help").ok,"actual personal motivation")
		door(s,"operations");ck(look(s,"deploy").pages.size()>=5,"actual first briefing");door(s,"road")
		look(s,"rhea-field");var point=s.map_data().points.filter(func(p):return p.id=="wild10")[0]
		ck(go(s,Vector2i(point.x,point.y)) and s.read_field_phenomenon("wild10").ok,"partner observation")
		look(s,"wild10");ck(s.action("move","Reconcile").ok and s.bind_chance("Material")==1.0,"informed bind")
		ck(s.action("bind","Material",.999).get("bound",false) and s.g.party.size()==2,"earned field partner")
		door(s,"motel");look(s,"heal")
		look(s,"clerk");look(s,"registerClue");door(s,"hall");look(s,"broadcastClue")
		door(s,"guest04");look(s,"story-guest-four-card");look(s,"story-guest-four-case");ck(s.place_attachment_card(),"place card");door(s,"hall");door(s,"guest04");look(s,"story-guest-four-card");ck(s.attachment_status()=="filed","real restoration finding");door(s,"hall")
		door(s,"guest08");look(s,"story-guest-eight-tape");look(s,"story-guest-eight-screen");ck(s.start_recording_trial("silence"),"recording test");look(s,"story-guest-eight-screen");look(s,"story-guest-eight-tape");ck(s.recording_status()=="filed","actual retained intention");door(s,"hall")
		door(s,"guest12");look(s,"story-guest-twelve-meal");look(s,"story-guest-twelve-bird");ck(s.open_antechamber("share"),"actual relationship threshold");look(s,"guest12-memory");ck(s.g.antechamber=="filed","shared refuge finding");door(s,"hall")
		look(s,"rhea-midpoint");ck(s.resolve_rhea_midpoint("uncertain").ok,"midpoint");ck(s.submit_case_theory("00-13","protective"),"file hypothesis")
		door(s,"thirteen");look(s,"occupant");look(s,"occupant");ck(s.choose_witness("private"),"actual witness consent")
		ck(s.save_case("user://playable-continuity-before.json"),"actual case checkpoint")
		ck(look(s,"benediction").kind!="battle","must hear both guests")
		for row in [["inez","letter"],["inez","future"],["cal","signal"],["cal","silence"]]:
			look(s,row[0]);ck(s.commit_witness_interview(row[0],row[1]).pages.size()>0,"record actual guest testimony "+str(row))
		if entry[0]=="AWE-004":record_fixture(s,"01-before-carrier")
		look(s,"benediction")
		if s.g.battle==null:quit(1);return
		for i in range(12):
			if s.g.battle==null or s.g.battle.phase==2:break
			attack(s)
		ck(s.g.battle!=null and s.g.battle.phase==2,"actual escalation")
		if entry[0]=="AWE-004":record_fixture(s,"02-carrier-inversion")
		if s.g.battle==null or s.g.battle.phase!=2:continue
		# Both are explicit battle procedures and consume enemy turns.
		s.action("move","Observe")
		if s.g.battle!=null:s.action("move","Reconcile")
		ck(s.g.battle!=null and s.carrier_protocol().ready,"observed and synchronized through actual turns")
		if s.g.battle==null:continue
		ck(s.save_case("user://playable-continuity-carrier.json"),"actual carrier checkpoint")
		var result=s.action("carrier","separate")
		ck(result.get("evidence_resolution",false) and s.flag("boss") and s.g.battle==null,"actual non-destructive carrier separation")
		look(s,"resolve");ck(s.resolve(entry[2]),"select "+entry[2]);look(s,"occupant")
		look(s,"inez");look(s,"cal");ck(s.g.observations.has("aftercare-inez-request") and s.g.observations.has("aftercare-cal-request"),"specific guest consent")
		door(s,"hall");door(s,"guest04");look(s,"story-guest-four-card");door(s,"hall");door(s,"guest08");look(s,"story-guest-eight-tape");door(s,"hall");door(s,"guest12");look(s,"story-guest-twelve-bird");door(s,"hall");door(s,"thirteen");look(s,"inez");look(s,"cal")
		ck(s.g.observations.has("aftercare-inez-close") and s.g.observations.has("aftercare-cal-close"),"personal belongings returned")
		door(s,"hall");door(s,"motel");var before=s.g.credits;var delivery=look(s,"clerk");ck(s.g.witnessCase.reported and s.g.observations.has("aftercare-noor-close") and delivery.pages.size()>=5 and s.g.credits==before+35,"Noor gift and consented private message delivered once together");ck(s.acknowledge_liminal("mara"),"Mara sees the guests are safe");look(s,"clerk");ck(s.g.credits==before+35,"no duplicate award");door(s,"road");door(s,"operations")
		look(s,"certify");ck(s.g.completed,"certified");look(s,"rhea-closing");ck(s.resolve_closing("figured").ok,"closing choice");look(s,"rhea-closing");ck(s.acknowledge_liminal("hook"),"surviving signal")
		look(s,"heal");door(s,"expedition");look(s,"realm-guide");look(s,"realm-astral");ck(s.enter_realm("astral").ok,"separate Astral launch")
		look(s,"astral-approach-west");look(s,"astral-approach-east");look(s,"traversal-astral-approach")
		ck(s.establish_traversal("astral-approach-span","partner",0),"actual bridge");door(s,"astral");look(s,"astral-fold-console")
		if entry[0]=="AWE-004":record_fixture(s,"03-fold-console")
		ck(not s.valid_cell(Vector2i(9,5),s.map_data()),"gap is genuinely blocked")
		ck(not s.align_liminal_fold(0).ok and not s.valid_cell(Vector2i(9,5),s.map_data()),"wrong orientation does not invent path")
		ck(s.align_liminal_fold(1).ok and s.valid_cell(Vector2i(9,5),s.map_data()),"correct alignment enables actual traversal")
		ck(go(s,Vector2i(9,5)),"walk through previously absent geometry")
		look(s,"astral-witness-lens");ck(s.acknowledge_liminal("lens"),"lens account acknowledged");look(s,"astral-west");look(s,"astral-east")
		ck(not s.flag("astralCrown"),"plinths alone do not resolve guardian");look(s,"astral-terminus")
		ck(s.g.battle!=null and s.g.battle.kind=="astral_guardian","native guardian")
		if s.g.battle==null:quit(1);return
		ck(not s.action("guardian","stabilize").ok,"cannot skip procedure")
		if entry[0]=="AWE-001":
			# Lose by refusing all attacks, then physically traverse back through the return tether.
			for turn in range(120):
				if s.g.battle==null:break
				s.action("move","Observe")
			ck(s.g.map=="expedition" and s.g.liminalChapter.guardian==null and not s.flag("astralCrown"),"guardian failure returns safely without completion")
			if s.g.map!="expedition":quit(1);return
			look(s,"realm-astral");ck(s.enter_realm("astral").ok,"retry from tether")
			door(s,"astral");look(s,"astral-terminus")
			ck(s.g.battle!=null and s.g.battle.kind=="astral_guardian","retry preserves physical path and encounter")
		if entry[0]=="AWE-007":
			# Defeat is a real alternate resolution, not a fabricated flag.
			for turn in range(40):
				if s.g.battle==null:break
				var hit=attack(s)
				if not hit.get("ok",false):break
			ck(s.g.liminalChapter.guardian=="defeat","actual damage-based guardian resolution")
		else:
			for move in ["Observe","Scan Field","Reconcile"]:
				if s.g.battle!=null:ck(s.action("move",move).ok,"guardian "+move)
			ck(s.guardian_ready(),"readings stabilize angle")
			if entry[0]=="AWE-004":
				record_fixture(s,"04-guardian-ready")
				ck(s.save_case("user://guardian-pending.json"),"save in-progress guardian")
				var restored_guardian=State.new()
				ck(restored_guardian.load_case("user://guardian-pending.json") and restored_guardian.guardian_ready(),"restore exact guardian procedures")
			ck(s.action("guardian","stabilize").get("guardian_stabilized",false),"actual peaceful guardian resolution")
		door(s,"astral_vault");look(s,"astral-june");look(s,"astral-heart");ck(s.complete_astral("listen").ok,"earned ticket")
		door(s,"astral");door(s,"expedition");look(s,"realm-return-desk");ck(s.acknowledge_liminal("astral_return"),"ticket reported");look(s,"realm-dark");ck(s.enter_realm("dark").ok,"separate Dark launch");look(s,"dark-phone");look(s,"dark-ticket")
		if entry[0]=="AWE-004":record_fixture(s,"05-dark-loop")
		var station=s.map_data().doors.filter(func(v):return v.to=="dark_station")[0]
		ck(go(s,Vector2i(station.x,station.y)) and s.g.map=="dark_street" and s.g.liminalChapter.loop==1,"the street physically returns once")
		ck(s.position()==Vector2i(8,12),"return to telephone")
		if entry[0]=="AWE-004":
			ck(s.save_case("user://loop-pending.json"),"save after first loop")
			var loop_re=State.new()
			ck(loop_re.load_case("user://loop-pending.json") and loop_re.g.liminalChapter.loop==1 and loop_re.position()==Vector2i(8,12),"restore first loop and safe position")
			ck(loop_re.route(Vector2i(station.x,station.y)).is_empty(),"second attempt cannot repeat loop")
		look(s,"dark-loop-marker");look(s,"dark-side-alley");ck(s.g.liminalChapter.loop==3,"mark and side passage stabilize")
		door(s,"dark_lost_property")
		if entry[0]=="AWE-004":record_fixture(s,"06-lost-property")
		look(s,"dark-lost-bag");ck(s.acknowledge_liminal("lost"),"June corrects the bag record");door(s,"dark_street");door(s,"dark_station");look(s,"dark-board");look(s,"dark-june");door(s,"dark_platform");look(s,"dark-signal");look(s,"dark-speaker")
		if entry[0]=="AWE-007":
			ck(s.resolve_dark("confront").ok,"actual Broadcastor confrontation")
			for turn in range(40):
				if s.g.battle==null:break
				var hit=attack(s)
				if not hit.get("ok",false):break
			ck(s.flag("darkFiled") and s.g.realmChoices.dark=="confront","actual combat rescue")
		else:ck(s.resolve_dark("silence").ok,"actual rescue")
		if entry[0]=="AWE-004":record_fixture(s,"07-platform-resolved")
		door(s,"dark_station");door(s,"dark_street");door(s,"expedition");look(s,"realm-june-return");ck(s.flag("darkReunited"),"June reunited")
		if entry[0]=="AWE-004":record_fixture(s,"08-reunion")
		door(s,"operations");look(s,"rhea-closing");ck(s.acknowledge_liminal("debrief"),"joint debrief completes arc")
		var file="user://playable-continuity.json";ck(s.save_case(file),"save entire journey");var restored=State.new();ck(restored.load_case(file) and restored.g.completed and restored.g.closingChoice=="figured" and restored.g.decision==entry[2] and restored.flag("carrierSeparated") and restored.flag("trainingCalibrated") and restored.flag("darkReunited") and restored.g.party.size()==2,"all independently earned state survives one record")
	print("CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
