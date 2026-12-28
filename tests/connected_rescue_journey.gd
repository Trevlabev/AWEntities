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

func checkpoint(s,name:String):
	var path=OS.get_environment("RESCUE_FIXTURES")
	if not path.is_empty():ck(s.save_case(path+"/"+name+".json"),"saved connected "+name)
func run():
	var s=State.new();look(s,"register");ck(s.register_recruit("Marlow").ok,"new recruit registered")
	look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"ground choice");look(s,"story-notice");look(s,"briefing")
	ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal");look(s,"starter4");ck(s.choose("AWE-004"),"Motif relationship");look(s,"training")
	if not fight(s,"training"):quit(1);return
	look(s,"heal");look(s,"rival");if not fight(s,"rival"):quit(1);return
	door(s,"operations");ck(look(s,"deploy").pages.size()>=5,"deployment briefing")
	s.g.liminalChapter=State.Liminal.legacy() # pre-Liminal save retains original expedition order
	checkpoint(s,"01-deployed")
	door(s,"expedition");ck(s.room_objective().contains("June"),"new player knows why to enter")
	look(s,"realm-guide");look(s,"realm-astral");ck(s.enter_realm("astral").ok,"launch")
	look(s,"astral-approach-west");look(s,"astral-approach-east");look(s,"traversal-astral-approach")
	ck(s.establish_traversal("astral-approach-span","partner",0),"bridge");door(s,"astral");look(s,"astral-west");look(s,"astral-east");door(s,"astral_vault");look(s,"astral-june");look(s,"astral-heart");ck(s.complete_astral("listen").ok,"record ticket")
	door(s,"astral");door(s,"expedition");ck(s.room_objective().contains("11:17"),"clear ticket destination")
	checkpoint(s,"02-ticket")
	look(s,"realm-dark");ck(s.enter_realm("dark").ok,"Dark entry");look(s,"dark-phone");look(s,"dark-ticket");door(s,"dark_station");look(s,"dark-board");look(s,"dark-june");door(s,"dark_platform");look(s,"dark-signal");look(s,"dark-speaker")
	checkpoint(s,"03-resolution")
	ck(s.resolve_dark("silence").ok,"disconnect speaker");door(s,"dark_station");door(s,"dark_street");door(s,"expedition");look(s,"realm-june-return");ck(s.flag("darkReunited"),"human reunion")
	checkpoint(s,"04-reunion")
	ck(s.save_case("user://connected-rescue.json"),"save");var re=State.new();ck(re.load_case("user://connected-rescue.json") and re.flag("darkReunited"),"restore actual journey")
	print("CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
