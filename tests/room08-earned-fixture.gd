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
	for entry in [["AWE-004","starter4","protect"]]:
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
		door(s,"guest08");look(s,"story-guest-eight-tape");var offer=look(s,"story-guest-eight-screen");ck(offer.kind=="recordingTrial","native recording challenge offered");ck(s.save_case("user://181-room08-ready.json"),"earned unpowered recording fixture")
	print("ROOM08 FIXTURE ",checks-failures,"/",checks);quit(int(failures>0))
