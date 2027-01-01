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
			var key=str(s.g.map)+":"+to
			if not s.g.visited.has(to) and key in ["reception:orientation","orientation:lab","lab:operations","operations:road"]:
				var cast=s.directorate_handoff(d)
				var expected=2 if key=="reception:orientation" else 1
				ck(cast.size()==expected,"actual staged actor departure "+key)
				for actor in cast:
					var previous=s.map_data().points.filter(func(p):return p.id==actor.point)[0]
					var at=Vector2i(previous.x,previous.y)
					for cell in actor.path:
						ck(abs(cell.x-at.x)+abs(cell.y-at.y)==1 and s.valid_cell(cell,s.map_data()),"actor route uses walkable adjacent tile")
						at=cell
					ck(at==Vector2i(d.x,d.y),"actor exits through actual shared doorway")
			if key=="reception:orientation" and not s.g.visited.has(to):
				var route=s.route(Vector2i(d.x,d.y))
				if route.steps.size()>0:
					for step in route.steps.slice(0,-1):s.step(step.x,step.y)
					s.save_case("user://directorate-first-exit.json")
			var first_arrival=not s.g.visited.has(to)
			var prev_map=str(s.g.map)
			ck(go(s,Vector2i(d.x,d.y)) and s.g.map==to,"actual doorway "+to)
			if first_arrival and key in ["orientation:lab","lab:operations","operations:road"]:
				var arriving=State.DirectorateContinuity.arrival(s,prev_map)
				ck(arriving.size()==(2 if key=="orientation:lab" else 1),"actual staged destination arrival "+key)
				for actor in arriving:
					var at:Vector2i=actor.origin
					for cell in actor.path:
						ck(abs(cell.x-at.x)+abs(cell.y-at.y)==1 and s.valid_cell(cell,s.map_data()),"arrival walks native floor")
						at=cell
			return
	ck(false,"door "+to)
func attack(s)->Dictionary:
	var p=s.g.party[int(s.g.active)]
	var options=s.battle_techniques(p).filter(func(n):return s.data.moves[n].get("power",0)>0 and s.move_details(n).allowed)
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

func near_extra(s,id:String)->bool:
	var points=s.field_points().filter(func(p):return p.id==id)
	return points.size()==1 and go(s,Vector2i(points[0].x,points[0].y))
func available_topic(s,point:String,id:String)->bool:
	return s.personhood_topics(point).any(func(r):return r.id==id)
func test_topic(s,point:String,id:String,expect:bool,once:bool=false):
	ck(near_extra(s,point),"actual contact "+point)
	var before=s.g.duplicate(true);var offers=s.personhood_topics(point);var item=offers.filter(func(row):return row.id==id)
	ck((item.size()==1)==expect,"FABULA correct admission "+id)
	ck(s.g==before,"menu inspection read-only "+id)
	if not expect or item.is_empty():return
	ck(item[0].pages.size()>0 and item[0].pages.all(func(p):return p.text.length()<=180),"authored conversational pages "+id)
	ck(not s.personhood_complete(point,id,"invalid-receipt","user://fabula-context.json") and s.g==before,"reject wrong completion token "+id)
	ck(s.personhood_complete(point,id,item[0].token,"user://fabula-context.json"),"actual displayed topic completion "+id)
	var old=before.duplicate(true);var next=s.g.duplicate(true);old.erase("personhood");next.erase("personhood")
	ck(old==next,"topic has no mechanical mutation "+id)
	ck(available_topic(s,point,id)!=once,"repetition rule "+id)
	if once:
		var reload=State.new();ck(reload.load_case("user://fabula-context.json") and reload.g.personhood.seen.has(id) and not available_topic(reload,point,id),"durable receipt, no repeated once topic "+id)
func recover_extra(s,id:String,key:String):
	ck(near_extra(s,id),"actual record point "+id)
	var r=s.interact(id);ck(r.get("kind","")=="dialogue" and s.g.observations.has(key),"actual optional record recovered "+key)
func staff(s,point:String,words:String):
	ck(near_extra(s,point),"actual personnel contact "+point)
	var before=s.g.duplicate(true);var r=s.interact(point)
	ck(r.get("kind","")=="dialogue" and r.get("pages",[]).any(func(p):return words in str(p.text)),"physical contextual staff exchange "+point+" / "+words)
	ck(s.g==before,"personnel dialogue read-only "+point)

func unit_xp(u:Dictionary)->int:return int(u.level)*14+int(u.xp)
func run():
	var old_dark=OS.get_environment("OLD_DARK_FIXTURE")
	if not old_dark.is_empty():
		var old=State.new();ck(old.load_case(old_dark) and not old.dark_expanded() and old.g.map=="dark_platform","actual 0.39 active dark save retains legacy chapter")
		var legacy=old.map_data().doors.filter(func(d):return d.to=="dark_station")[0]
		ck(old.door_open(legacy),"legacy waiting room doorway stays open")
	for entry in [["AWE-001","starter1","protect"],["AWE-004","starter4","protect"],["AWE-007","starter7","protect"]]:
		var s=State.new();s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
		staff(s,"personnel-staff-one","timesheet")
		recover_extra(s,"vestigia-packet-appointments","vestigia-vst-r01");staff(s,"personnel-staff-two","unfinished identity review")
		look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal")
		look(s,entry[1]);ck(s.save_case("user://150-before-binding-"+entry[0]+".json"),"earned lab at actual chosen pod");ck(s.choose(entry[0]),"voluntary partner "+entry[0]);look(s,"training")
		for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"actual practice "+move)
		ck(s.action("calibrate","complete").get("training_calibrated",false),"nonviolent lesson")
		test_topic(s,"training","fabula_vale_ontology",true);test_topic(s,"training","fabula_vale_care",false);test_topic(s,"training","fabula_vale_relation",false);test_topic(s,"training","fabula_vale_continuity",false)
		recover_extra(s,"vestigia-packet-correspondence","vestigia-vst-r06");test_topic(s,"training","fabula_vale_relation",true);staff(s,"research-staff-one","unsuccessful trials");staff(s,"maintenance-staff-one","unconnected as yesterday")
		if entry[0]=="AWE-004":ck(s.save_case("user://fabula-optional-lab.json"),"real optional topic browser fixture")
		look(s,"heal")
		if entry[0]=="AWE-004":
			for q in s.field_points():
				if q.id=="rival":go(s,Vector2i(q.x,q.y));break
			ck(s.save_case("user://chapter-before-rhea.json"),"actual pre-evaluation fixture")
		look(s,"rival");if not fight(s,"rival"):continue
		look(s,"rival");ck(s.resolve_rhea_motivation("help").ok,"actual personal motivation")
		door(s,"operations");ck(look(s,"deploy").pages.size()>=5,"actual first briefing");door(s,"road")
		look(s,"rhea-field");var point=s.map_data().points.filter(func(p):return p.id=="wild10")[0]
		ck(go(s,Vector2i(point.x,point.y)) and s.read_field_phenomenon("wild10").ok,"partner observation")
		look(s,"wild10");ck(s.action("move","Reconcile").ok and s.bind_chance("Material")==1.0,"informed bind")
		ck(s.action("bind","Material",.999).get("bound",false) and s.g.party.size()==2,"earned field partner")
		door(s,"motel");look(s,"heal")
		look(s,"clerk");look(s,"registerClue");door(s,"hall")
		if entry[0]=="AWE-004":ck(s.save_case("user://094-hall-unrevealed.json"),"earned hall before reveal")
		look(s,"broadcastClue")
		door(s,"guest04");look(s,"story-guest-four-card");look(s,"story-guest-four-case");ck(s.place_attachment_card(),"place card");door(s,"hall");door(s,"guest04");look(s,"story-guest-four-card");ck(s.attachment_status()=="filed","real restoration finding");door(s,"hall")
		door(s,"guest08");look(s,"story-guest-eight-tape");look(s,"story-guest-eight-screen");ck(s.start_recording_trial("silence"),"recording test");look(s,"story-guest-eight-screen");look(s,"story-guest-eight-tape");ck(s.recording_status()=="filed","actual retained intention");door(s,"hall")
		door(s,"guest12");look(s,"story-guest-twelve-meal");look(s,"story-guest-twelve-bird");ck(s.open_antechamber("share"),"actual relationship threshold");look(s,"guest12-memory");ck(s.g.antechamber=="filed","shared refuge finding");door(s,"hall")
		look(s,"rhea-midpoint");ck(s.resolve_rhea_midpoint("uncertain").ok,"midpoint");ck(s.submit_case_theory("00-13","protective"),"file hypothesis")
		if entry[0]=="AWE-004":ck(s.save_case("user://chapter-before-thirteen.json"),"actual hall entry fixture")
		door(s,"thirteen");look(s,"occupant");look(s,"occupant");ck(s.choose_witness("private"),"actual witness consent")
		ck(s.save_case("user://playable-continuity-before.json"),"actual case checkpoint")
		ck(look(s,"benediction").kind!="battle","must hear both guests")
		for row in [["inez","letter"],["inez","future"],["cal","signal"],["cal","silence"]]:
			look(s,row[0]);ck(s.commit_witness_interview(row[0],row[1]).pages.size()>0,"record actual guest testimony "+str(row))
		var offer=look(s,"benediction");ck(offer.kind=="carrierFieldOffer" and s.g.battle==null,"actual prepared field intervention offered outside battle")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-carrier-field.json"),"actual carrier intervention fixture")
		ck(s.save_case("user://return-carrier-field-"+entry[0]+".json"),"earned carrier-field per-starter record")
		ck(not s.carrier_field_action("remove").ok and s.g.returnSpine.carrier_steps.is_empty(),"wrong evidence does not commit")
		var active_before=unit_xp(s.g.party[0]);var bench_before=unit_xp(s.g.party[1])
		for choice in ["letter","recording","refuge"]:ck(s.carrier_field_action(choice).ok,"actual carrier finding "+choice)
		ck(unit_xp(s.g.party[0])-active_before==12 and unit_xp(s.g.party[1])-bench_before==6,"meaningful peaceful resolution rewards both actual partners")
		ck(s.flag("boss") and s.flag("carrierSeparated") and s.g.battle==null,"evidence-led non-destructive field separation")
		ck(not s.carrier_field_action("refuge").ok,"no duplicate field result")
		look(s,"resolve");ck(s.resolve(entry[2]),"select "+entry[2]);look(s,"occupant")
		ck(look(s,"rhea-thirteen").pages.size()==3,"real Rhea reflection after hearing guests and separating signal")
		look(s,"inez");look(s,"cal");ck(s.g.observations.has("aftercare-inez-request") and s.g.observations.has("aftercare-cal-request"),"specific guest consent")
		door(s,"hall");door(s,"guest04");look(s,"story-guest-four-card");door(s,"hall");door(s,"guest08");look(s,"story-guest-eight-tape");door(s,"hall");door(s,"guest12");look(s,"story-guest-twelve-bird");door(s,"hall");door(s,"thirteen");look(s,"inez");look(s,"cal")
		ck(s.g.observations.has("aftercare-inez-close") and s.g.observations.has("aftercare-cal-close"),"personal belongings returned")
		test_topic(s,"inez","fabula_inez_keepsake",true,true);test_topic(s,"cal","fabula_cal_quiet_tape",true,true);test_topic(s,"occupant","fabula_noor_quiet",false)
		door(s,"hall");door(s,"motel");var before=s.g.credits;var delivery=look(s,"clerk");ck(s.g.witnessCase.reported and s.g.observations.has("aftercare-noor-close") and delivery.pages.size()>=5 and s.g.credits==before+35,"Noor gift and consented private message delivered once together");ck(s.acknowledge_liminal("mara"),"Mara sees the guests are safe");look(s,"clerk");ck(s.g.credits==before+35,"no duplicate award");look(s,"heal")
		test_topic(s,"clerk","fabula_mara_callback",true,true);door(s,"hall");door(s,"thirteen");test_topic(s,"occupant","fabula_noor_quiet",true,true);door(s,"hall");door(s,"motel")
		var before_cert=unit_xp(s.g.party[0]);var bench_cert=unit_xp(s.g.party[1])
		var cert=look(s,"return-radio");ck(s.g.completed,"certified by motel radio");ck(unit_xp(s.g.party[0])-before_cert==8 and unit_xp(s.g.party[1])-bench_cert==4,"certification rewards successful investigation once");ck(s.manifestation_details(0).ready,"starter naturally reaches first evolution by certification");ck(cert.pages.all(func(p):return p.text.length()<=180),"certification reads as short conversational pages");look(s,"return-radio");ck(s.resolve_closing("figured").ok,"closing choice");ck(not s.enter_realm("astral").ok,"no menu shortcut to Astral");look(s,"return-radio");
		if entry[0]=="AWE-004":ck(s.save_case("user://return-before-rupture.json"),"actual motel rupture fixture")
		ck(s.acknowledge_liminal("hook") and s.g.map=="astral_approach" and s.g.returnSpine.ruptured,"surviving signal causes real displacement");ck(not s.acknowledge_liminal("hook"),"rupture is one-shot");ck(not s.door_open(s.map_data().doors[0]),"false tether closed");ck(s.save_case("user://return-rupture.json"),"persist real arrival")
		look(s,"astral-approach-west");look(s,"astral-approach-east");look(s,"traversal-astral-approach")
		ck(s.establish_traversal("astral-approach-span","partner",0),"actual bridge");door(s,"astral");look(s,"astral-fold-console")
		if entry[0]=="AWE-004":
			ck(s.save_case("user://return-before-fold.json"),"actual Crossing fixture")
			var old_path=OS.get_environment("OLD_RETURN_FIXTURE")
			if not old_path.is_empty():
				var legacy=State.new()
				ck(legacy.load_case(old_path) and not legacy.astral_expanded(),"actual 0.38 active Astral save retains established routes")
				ck(legacy.map_data().doors.any(func(d):return d.to=="astral_vault" and legacy.door_visible(d)),"legacy map retains Heart route")
		ck(not s.valid_cell(Vector2i(9,5),s.map_data()),"gap is genuinely blocked")
		ck(not s.align_liminal_fold(0).ok and not s.valid_cell(Vector2i(9,5),s.map_data()),"wrong orientation does not invent path")
		ck(s.align_liminal_fold(1).ok and s.valid_cell(Vector2i(9,5),s.map_data()),"correct alignment enables actual traversal")
		ck(go(s,Vector2i(9,5)),"walk through previously absent geometry")
		look(s,"astral-witness-lens");
		if entry[0]=="AWE-004":ck(s.save_case("user://return-after-fold.json"),"actual lens fixture")
		ck(s.acknowledge_liminal("lens"),"lens account acknowledged");look(s,"astral-west");look(s,"astral-east")
		ck(not s.flag("astralCrown"),"plinths alone do not resolve guardian")
		ck(s.astral_expanded(),"new rupture admits expanded chapter")
		door(s,"astral_archive")
		look(s,"archive-correlator");ck(not s.astral_puzzle_action("archive","substituted").ok,"cannot substitute unobserved record")
		look(s,"archive-origin");look(s,"archive-substituted");ck(look(s,"archive-correlator").kind=="astralPuzzle","independent archive record correlation")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-archive-before.json"),"actual archive correlation fixture")
		ck(not s.astral_puzzle_action("archive","two").ok and s.g.astralTopology.archive==null,"wrong correlation leaves route closed")
		ck(s.astral_puzzle_action("archive","substituted").ok,"actual archive relation committed")
		door(s,"astral_gallery");ck(s.main_assignment().title=="GEOMETRY WITHOUT MATTER" and s.main_assignment().description==s.room_objective(),"field terminal follows active chapter and location");look(s,"gallery-near");look(s,"gallery-far");look(s,"gallery-alignment")
		for q in State.AstralTopology.BRIDGE:ck(not s.valid_cell(q,s.map_data()),"blocked gallery span "+str(q))
		if entry[0]=="AWE-004":ck(s.save_case("user://return-gallery-before.json"),"actual pre-gallery alignment fixture")
		ck(not s.astral_puzzle_action("gallery","apart").ok,"wrong gallery alignment")
		ck(s.astral_puzzle_action("gallery","convergent").ok,"physical observation alignment")
		var recorded=s.g.observations.duplicate();s.g.observations.erase("gallery-far")
		ck(not s.save_case("user://forged-gallery.json"),"reject forged alignment without second reading");s.g.observations=recorded
		for q in State.AstralTopology.BRIDGE:ck(s.valid_cell(q,s.map_data()),"committed bridge cell "+str(q))
		ck(go(s,Vector2i(16,12)),"actually walk onto manifested span")
		ck(s.save_case("user://return-gallery-bridge.json"),"save while physically on bridge")
		var bridge_reload=State.new();ck(bridge_reload.load_case("user://return-gallery-bridge.json"),"reload on manifested bridge");s=bridge_reload
		ck(s.projection_available() and s.project_to_interstice().ok,"projection admits committed bridge anchor")
		ck(s.return_from_interstice().ok and s.g.map=="astral_gallery" and s.g.x==16 and s.g.y==12,"projection restores exact bridge cell")
		look(s,"gallery-echo");ck(s.g.observations.has("gallery-echo"),"inspect retained image across physical bridge")
		door(s,"astral_tribunal");look(s,"tribunal-voice");look(s,"tribunal-left");look(s,"tribunal-right");look(s,"tribunal-choice")
		if entry[0]=="AWE-004":ck(s.save_case("user://179-tribunal-before.json"),"real pre-tribunal fixture")
		ck(not s.astral_puzzle_action("tribunal","erase").ok,"decline forced erasure")
		ck(s.astral_puzzle_action("tribunal","both").ok,"both distinct relations preserved")
		var prior=s.g.astralTopology.tribunal;s.g.astralTopology.tribunal=null
		ck(not s.start_tribunal_battle().has("kind"),"cannot trigger guardian without proven relation");s.g.astralTopology.tribunal=prior
		ck(look(s,"tribunal-guardian").kind=="tribunalGuardianOffer","actual guardian route choice")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-tribunal-guardian.json"),"actual guardian offer fixture")
		ck(s.save_case("user://return-tribunal-guardian-"+entry[0]+".json"),"earned tribunal-guardian per-starter record")
		if entry[0]=="AWE-007":
			ck(s.start_tribunal_battle().kind=="battle","actual guardian battle admitted")
			ck(s.g.battle!=null and s.g.battle.kind=="astral_guardian","native guardian")
			if s.g.battle==null:quit(1);return
			ck(not s.action("guardian","stabilize").ok,"cannot skip procedure")
			for move in ["Observe","Scan Field","Reconcile"]:
				if s.g.battle!=null:ck(s.action("move",move).ok,"guardian "+move)
			ck(s.guardian_ready(),"readings stabilize angle")
			ck(s.action("guardian","stabilize").get("guardian_stabilized",false),"actual peaceful guardian resolution")
		else:
			ck(not s.astral_puzzle_action("guardian","force").ok,"wrong reflection not committed")
			ck(s.astral_puzzle_action("guardian","reflection").ok,"separate real guardian and reflection")
			ck(s.astral_puzzle_action("guardian","relation").ok,"hold both positions and release guardian")
		ck(s.flag("astralCrown"),"qualified guardian opens Heart")

		door(s,"astral_vault");look(s,"astral-june");look(s,"astral-heart")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-heart-before.json"),"actual pre-resolution Heart fixture")
		var astral_xp=s.g.party.map(func(u):return unit_xp(u));ck(s.complete_astral("listen").ok,"earned ticket")
		ck(unit_xp(s.g.party[0])>=astral_xp[0] and s.g.party.map(func(u):return unit_xp(u))!=astral_xp,"actual Heart discovery rewards conscious team")
		ck(s.g.returnSpine.artifact=="recovered","unique Return Switch recovered")
		var old_money=s.g.credits;var after_astral=s.g.party.map(func(u):return unit_xp(u));ck(not s.complete_astral("return").ok and s.g.credits==old_money and s.g.party.map(func(u):return unit_xp(u))==after_astral,"no duplicate artifact or XP reward")
		look(s,"astral-heart");
		if entry[0]=="AWE-004":ck(s.save_case("user://return-heart-exit.json"),"actual heart fixture")
		ck(s.return_from_heart().ok and s.g.map=="lab","real doorway return to lab")
		var debrief=look(s,"return-switch")
		ck(debrief.kind=="liminalAstralReturn" and not s.g.liminalChapter.astral_return,"Meridian encounter uses the existing uncommitted acknowledgement")
		ck(debrief.pages.filter(func(p):return str(p.speaker).begins_with("ANIKA RAO")).size()==6 and debrief.pages.any(func(p):return p.get("crisis_sequence","")=="independent") and debrief.pages.filter(func(p):return str(p.text).contains("Anika Rao, Meridian")).size()==1 and debrief.pages.any(func(p):return str(p.text).contains("aren't connected to your array")),"Meridian scientist is present on the real mandatory route; one introduction and independent reading")
		ck(debrief.pages.any(func(p):return p.get("crisis_sequence","")=="independent" and "incompatible destinations" in str(p.text) and "both remain valid" in str(p.text)),"cross-domain crisis explicitly stated")
		var again=s.interact("return-switch")
		ck(again.pages==debrief.pages and not s.g.liminalChapter.astral_return,"interrupted conversation is replayable without mutating progress")
		ck(s.acknowledge_liminal("astral_return"),"ticket and artifact debrief")
		staff(s,"research-staff-two","terminal's asking me for a distance");test_topic(s,"training","fabula_vale_care",true,true);ck(near_extra(s,"return-switch"),"return to physical artifact")
		ck(s.interact("return-switch").kind=="returnSwitch","Rao conversation completed once; artifact still available")
		ck(not s.enter_realm("dark").ok,"unbound switch cannot open doorway")
		ck(not s.return_switch_action("socket").ok,"cannot skip lamp test")
		ck(s.return_switch_action("test").ok and s.g.returnSpine.artifact=="examined","observe independent lamp")
		staff(s,"maintenance-staff-two","electrical repair");ck(near_extra(s,"return-switch"),"return to physical artifact after maintenance")
		ck(s.return_switch_action("socket").ok,"select correct address and socket switch")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-switch-offer.json"),"actual socket fixture")
		ck(s.start_direct_exposure("lab:return-switch").ok,"protagonist-only artifact ritual")
		var party=s.g.party.duplicate(true);ck(s.direct_exposure_action("withdraw").status=="withdrawn" and s.g.party==party and s.g.returnSpine.artifact=="socketed","withdraw preserves party, no false bind")
		ck(s.start_direct_exposure("lab:return-switch").ok,"reenter artifact ritual")
		ck(s.direct_exposure_action("inscribe").status=="active","inscribe ticket address")
		ck(s.save_case("user://return-switch-mid.json"),"persist active ritual")
		var resumed=State.new();ck(resumed.load_case("user://return-switch-mid.json") and resumed.direct_exposure_details().step==1,"restore midpoint exactly");s=resumed
		ck(s.g.party.map(func(u):return str(u.specimen_id)+":"+str(int(u.hp)))==party.map(func(u):return str(u.specimen_id)+":"+str(int(u.hp))),"specimen identity and HP survive ritual restore");party=s.g.party.duplicate(true)
		for action in ["anchor","attune","seal"]:ck(s.direct_exposure_action(action).ok,"artifact action "+action)
		ck(s.g.returnSpine.artifact=="bound" and s.g.party==party and s.g.directExposure.resolved.is_empty(),"attuned artifact not a creature or duplicate reward")
		if entry[0]=="AWE-004":ck(s.save_case("user://chapter-before-dark.json"),"actual first Return Switch launch fixture")
		var proof=s.g.returnSpine.ritual_receipt.duplicate();s.g.returnSpine.ritual_receipt=[];ck(not s.save_case("user://forged-return-switch.json"),"reject forged artifact state without full ritual receipt");s.g.returnSpine.ritual_receipt=proof
		ck(not s.start_direct_exposure("lab:return-switch").get("ok",false),"artifact cannot be rebound")
		ck(not s.enter_realm("dark").ok,"no route until independent return tether verified")
		ck(s.return_switch_action("prepare").ok,"verify tether")
		ck(s.enter_realm("dark").ok and s.g.map=="dark_street","operate artifact to enter Dark Place");var return_tether=s.map_data().doors.filter(func(d):return d.to=="expedition")[0];ck(go(s,Vector2i(return_tether.x,return_tether.y)) and s.g.map=="lab","voluntary retreat returns to lab, not expedition menu");look(s,"return-switch");ck(s.enter_realm("dark").ok,"operate same attuned artifact again");look(s,"dark-phone");look(s,"dark-ticket")
		var station=s.map_data().doors.filter(func(v):return v.to=="dark_station")[0]
		var route_to_loop=s.route(Vector2i(station.x,station.y))
		ck(not route_to_loop.is_empty(),"actual route to station loop")
		for idx in range(route_to_loop.steps.size()-1):
			var step=route_to_loop.steps[idx];ck(s.step(step.x,step.y),"walk toward the station")
		if entry[0]=="AWE-004":ck(s.save_case("user://092-before-dark-loop.json"),"actual pre-loop record")
		var last=route_to_loop.steps[-1];ck(s.step(last.x,last.y) and s.g.map=="dark_street" and s.g.liminalChapter.loop==1,"the street physically returns once")
		ck(s.position()==Vector2i(8,12),"return to telephone")
		look(s,"dark-loop-marker");look(s,"dark-side-alley");ck(s.g.liminalChapter.loop==3,"mark and side passage stabilize")
		if entry[0]=="AWE-004":
			ck(s.save_case("user://return-street-upgrade.json"),"actual street stage save")
			var historical=JSON.parse_string(FileAccess.get_file_as_string("user://return-street-upgrade.json"));historical.case.erase("darkTopology")
			var f=FileAccess.open("user://return-street-old-shape.json",FileAccess.WRITE);f.store_string(JSON.stringify(historical));f.close()
			var upgraded=State.new();ck(upgraded.load_case("user://return-street-old-shape.json") and upgraded.dark_expanded() and upgraded.position()==s.position() and upgraded.g.liminalChapter.loop==3,"old-shape street save upgrades without losing earned loop findings");s=upgraded
		var direct_lost=s.map_data().doors.filter(func(d):return d.to=="dark_lost_property")[0]
		ck(not s.door_visible(direct_lost) and not s.door_open(direct_lost),"no direct Lost Property shortcut before Underpass")
		door(s,"dark_underpass");ck(s.dark_expanded(),"new connected chapter physically entered")
		for q in State.DarkTopology.BRIDGE:ck(not s.valid_cell(q,s.map_data()),"unlit cell blocked "+str(q))
		ck(not s.dark_puzzle_action("switch","align").ok,"no remote operation of artifact")
		look(s,"underpass-june")
		var method="lamp" if entry[0]=="AWE-001" else "switch"
		var controls="underpass-"+method
		ck(look(s,controls).kind=="darkPuzzle","real light method "+method)
		if entry[0]=="AWE-004":ck(s.save_case("user://return-underpass-before.json"),"actual dark puzzle fixture")
		ck(s.save_case("user://179-underpass-"+method+".json"),"actual underpass "+method+" fixture")
		var wrong="platform" if method=="lamp" else "announcement"
		ck(not s.dark_puzzle_action(method,wrong).ok and s.g.darkTopology.light==null,"wrong alignment leaves path blocked")
		ck(s.dark_puzzle_action(method,"aim" if method=="lamp" else "align").ok,"illuminate actual walkway using "+method)
		for q in State.DarkTopology.BRIDGE:ck(s.valid_cell(q,s.map_data()),"real committed walkway cell "+str(q))
		ck(go(s,Vector2i(18,14)),"walk physically onto newly admitted grate")
		ck(s.save_case("user://return-underpass-bridge.json"),"save on actual physical Dark Place crossing")
		var under_reload=State.new();ck(under_reload.load_case("user://return-underpass-bridge.json") and under_reload.position()==Vector2i(18,14),"reload exact walkway anchor");s=under_reload
		ck(s.projection_available() and s.project_to_interstice().ok and s.return_from_interstice().ok and s.position()==Vector2i(18,14),"Interstice preserves new actual walkway anchor")
		look(s,"underpass-chalk");ck(State.DarkTopology.crossed(s.g),"far mark independently confirms actual crossing")
		door(s,"dark_lost_property");
		recover_extra(s,"vestigia-packet-appointment-envelope","vestigia-vst-r23")
		if entry[0]=="AWE-004":ck(s.save_case("user://chapter-lost-property.json"),"actual lost property fixture")
		look(s,"dark-lost-bag");ck(s.acknowledge_liminal("lost"),"June corrects the bag record")
		door(s,"dark_street");door(s,"dark_station");
		if entry[0]=="AWE-004":ck(s.save_case("user://chapter-station.json"),"actual station fixture")
		look(s,"dark-board");look(s,"dark-june")
		var legacy_platform=s.map_data().doors.filter(func(d):return d.to=="dark_platform")[0]
		ck(not s.door_open(legacy_platform),"no platform shortcut around independent circuit")
		door(s,"dark_signal_house");look(s,"signal-june");look(s,"signal-speaker-circuit");look(s,"signal-patchboard");ck(not s.dark_puzzle_action("circuit","isolate").ok,"single feed cannot establish independent exit")
		look(s,"signal-exit-circuit");ck(look(s,"signal-patchboard").kind=="darkPuzzle","two observed feeds admit actual test")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-signal-before.json"),"actual signal test fixture")
		ck(not s.dark_puzzle_action("circuit","both").ok and s.g.darkTopology.circuit.is_empty(),"wrong test does not isolate feeds")
		ck(s.dark_puzzle_action("circuit","isolate").ok and not State.DarkTopology.verified(s.g),"first circuit test is not completion")
		ck(s.save_case("user://return-circuit-mid.json"),"persist independent test stage")
		var circuit_reload=State.new();ck(circuit_reload.load_case("user://return-circuit-mid.json") and circuit_reload.g.darkTopology.circuit==["isolate"],"reload partially isolated circuit");s=circuit_reload
		ck(s.dark_puzzle_action("circuit","verify").ok and State.DarkTopology.verified(s.g),"real exit independently verified")
		var reads=s.g.observations.duplicate();s.g.observations.erase("signal-exit-circuit");ck(not s.save_case("user://fake-circuit.json"),"save rejects fabricated independent feed");s.g.observations=reads
		door(s,"dark_platform");look(s,"dark-signal");look(s,"dark-speaker");ck(not s.resolve_dark("confront").ok,"cannot bypass June's agency")
		look(s,"dark-june-platform");ck(look(s,"dark-speaker").kind=="darkResolution","actual informed choice for confrontation")
		ck(not s.resolve_dark("silence").ok,"cannot bypass prepared circuit procedure")
		if entry[0]=="AWE-004":ck(s.save_case("user://return-platform-prepared.json"),"actual platform prepared fixture")
		ck(s.save_case("user://return-platform-prepared-"+entry[0]+".json"),"earned platform-prepared per-starter record")
		if entry[0]=="AWE-007":
			ck(s.resolve_dark("confront").ok and s.g.battle.kind=="dark_guardian","actual Broadcastor fight")
			if not fight(s,"darkFiled"):continue
		else:
			ck(not s.dark_puzzle_action("intervention","exit").ok,"protect the exit line")
			ck(s.dark_puzzle_action("intervention","disconnect").ok and not s.flag("darkFiled"),"isolating horn not completed rescue")
			ck(s.save_case("user://return-platform-mid.json"),"persist isolated horn with exit powered")
			var platform_reload=State.new();ck(platform_reload.load_case("user://return-platform-mid.json"),"restore prepared intervention");s=platform_reload
			var before_dark=s.g.party.map(func(u):return unit_xp(u))
			ck(s.dark_puzzle_action("intervention","keep_exit").ok and s.flag("darkFiled"),"complete prepared platform resolution")
			ck(s.g.party.map(func(u):return unit_xp(u))!=before_dark,"actual peaceful platform resolution awards growth comparable to battle")
		ck(not s.flag("darkReunited"),"speaker silence is not rescue");look(s,"dark-exit-note");
		if entry[0]=="AWE-004":ck(s.save_case("user://return-dark-exit.json"),"actual platform exit fixture")
		ck(s.leave_dark_with_june().ok and s.g.map=="operations","June chooses real exit")
		if entry[0]=="AWE-004":ck(s.save_case("user://100-reunion-before.json"),"earned actual reunion fixture")
		var reunion=look(s,"return-june")
		ck(s.flag("darkReunited"),"June reunited")
		ck(reunion.pages.size()==7 and reunion.pages.any(func(p):return "I missed lunch" in str(p.text)) and reunion.pages.any(func(p):return "not on the clock" in str(p.text)),"concise reunion pays off first-day friendship")
		ck(reunion.pages.any(func(p):return "Medical first" in str(p.text)),"welfare precedes investigation")
		if entry[0]=="AWE-004":ck(s.save_case("user://100-debrief-before.json"),"earned actual debrief fixture")
		var closing=look(s,"rhea-closing")
		ck(closing.kind=="liminalDebrief" and closing.pages.size()==7 and closing.pages.any(func(p):return "duration blank" in str(p.text)) and closing.pages.any(func(p):return "off duty" in str(p.text)),"concise actual debrief protects June's agency")
		ck(not s.g.liminalChapter.debrief,"debrief remains uncommitted until acknowledgement")
		ck(s.acknowledge_liminal("debrief"),"joint debrief completes arc")
		if entry[0]=="AWE-004":ck(s.save_case("user://100-record-before.json"),"earned actual record fixture")
		var finale=look(s,"story-caseboard")
		ck(s.g.returnSpine.future and finale.kind=="episodeConclusion","future return entry")
		ck(finale.pages.any(func(p):return "punch card and envelope" in str(p.text)) and finale.pages.any(func(p):return "record, not a prediction" in str(p.text) and "as an order" in str(p.text)),"final return slip directly resolves opening clues without claiming prophecy")
		ck(finale.pages.filter(func(p):return str(p.speaker).begins_with("ANIKA RAO")).size()==2 and finale.pages.any(func(p):return "not sending someone out" in str(p.text) and "original slip" in str(p.text)) and finale.pages.any(func(p):return p.get("role")=="rao" and "independent review" in str(p.text)),"Meridian's competing agenda creates a real conflict at the climax")
		ck(finale.pages.any(func(p):return p.get("role")=="june" and "somewhere with the sky" in str(p.text).to_lower() and "I want to talk" in str(p.text)) and finale.pages.any(func(p):return p.get("role")=="rhea" and "come back together" in str(p.text)),"June and Rhea retain agency through the final beat")
		var postfinale=s.g.duplicate(true)
		ck(State.EpisodeConclusion.pages(s)==finale.pages and s.g==postfinale,"finale replay is read-only")
		test_topic(s,"return-june","fabula_june_normal",true,true);test_topic(s,"return-june","fabula_june_envelope",true,true);test_topic(s,"return-june","fabula_june_report",true);test_topic(s,"rhea-closing","fabula_rhea_after_emergency",true,true);test_topic(s,"deploy","fabula_mercer_complete",true,true)
		if entry[0]=="AWE-004":ck(s.save_case("user://fabula-optional-complete.json"),"real complete contextual fixture")
		ck(s.save_case("user://episode-zero-qualified-"+entry[0]+".json"),"starter-specific earned Episode Zero fixture")
		var file="user://right-of-return-full.json";ck(s.save_case(file),"save entire journey");var restored=State.new();ck(restored.load_case(file) and restored.g.completed and restored.g.closingChoice=="figured" and restored.g.decision==entry[2] and restored.flag("carrierSeparated") and restored.flag("trainingCalibrated") and restored.flag("darkReunited") and restored.g.party.size()==2,"all independently earned state survives one record")
	print("CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
