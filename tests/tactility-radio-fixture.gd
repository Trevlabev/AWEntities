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
	var old_dark=OS.get_environment("OLD_DARK_FIXTURE")
	if not old_dark.is_empty():
		var old=State.new();ck(old.load_case(old_dark) and not old.dark_expanded() and old.g.map=="dark_platform","actual 0.39 active dark save retains legacy chapter")
		var legacy=old.map_data().doors.filter(func(d):return d.to=="dark_station")[0]
		ck(old.door_open(legacy),"legacy waiting room doorway stays open")
	for entry in [["AWE-001","starter1","protect"],["AWE-004","starter4","protect"],["AWE-007","starter7","protect"]]:
		var s=State.new();s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
		look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal")
		look(s,entry[1]);ck(s.choose(entry[0]),"voluntary partner "+entry[0]);look(s,"training")
		for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"actual practice "+move)
		ck(s.action("calibrate","complete").get("training_calibrated",false),"nonviolent lesson")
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
		look(s,"clerk");look(s,"registerClue");door(s,"hall");look(s,"broadcastClue")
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
		ck(not s.carrier_field_action("remove").ok and s.g.returnSpine.carrier_steps.is_empty(),"wrong evidence does not commit")
		for choice in ["letter","recording","refuge"]:ck(s.carrier_field_action(choice).ok,"actual carrier finding "+choice)
		ck(s.flag("boss") and s.flag("carrierSeparated") and s.g.battle==null,"evidence-led non-destructive field separation")
		ck(not s.carrier_field_action("refuge").ok,"no duplicate field result")
		look(s,"resolve");ck(s.resolve(entry[2]),"select "+entry[2]);look(s,"occupant")
		ck(look(s,"rhea-thirteen").pages.size()==3,"real Rhea reflection after hearing guests and separating signal")
		look(s,"inez");look(s,"cal");ck(s.g.observations.has("aftercare-inez-request") and s.g.observations.has("aftercare-cal-request"),"specific guest consent")
		door(s,"hall");door(s,"guest04");look(s,"story-guest-four-card");door(s,"hall");door(s,"guest08");look(s,"story-guest-eight-tape");door(s,"hall");door(s,"guest12");look(s,"story-guest-twelve-bird");door(s,"hall");door(s,"thirteen");look(s,"inez");look(s,"cal")
		ck(s.g.observations.has("aftercare-inez-close") and s.g.observations.has("aftercare-cal-close"),"personal belongings returned")
		door(s,"hall");door(s,"motel");var before=s.g.credits;var delivery=look(s,"clerk");ck(s.g.witnessCase.reported and s.g.observations.has("aftercare-noor-close") and delivery.pages.size()>=5 and s.g.credits==before+35,"Noor gift and consented private message delivered once together");ck(s.acknowledge_liminal("mara"),"Mara sees the guests are safe");look(s,"clerk");ck(s.g.credits==before+35,"no duplicate award");look(s,"heal")
		for radio_point in s.map_data().points:
			if radio_point.id=="return-radio":ck(go(s,Vector2i(radio_point.x,radio_point.y)),"walk to actual radio");break
		ck(s.save_case("user://tactility-radio-ready.json"),"earned radio fixture before certification")
		print("RADIO FIXTURE ",checks, " failures ",failures);quit(int(failures>0));return
