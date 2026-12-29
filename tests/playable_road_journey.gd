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
	for entry in [["AWE-001","starter1"],["AWE-004","starter4"],["AWE-007","starter7"]]:
		var s=State.new();s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
		look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal")
		look(s,entry[1]);ck(s.choose(entry[0]),"voluntary partner "+entry[0]);look(s,"training");if not fight(s,"training"):continue
		look(s,"heal");look(s,"rival");if not fight(s,"rival"):continue
		look(s,"heal");door(s,"operations");ck(look(s,"deploy").pages.size()>=5,"actual field briefing");door(s,"road")
		var point=s.map_data().points.filter(func(p):return p.id=="wild10")[0]
		ck(go(s,Vector2i(point.x,point.y)),"actual road approach")
		ck(s.read_field_phenomenon("wild10").get("ok",false),"physical outline reading")
		var opening=s.interact("wild10");ck(opening.kind=="battle" and s.g.battle.observed,"actual prepared encounter")
		ck(s.action("move","Reconcile").ok and s.protocol_ready(),"player creates nonviolent binding opening")
		ck(s.bind_chance("Material")==1.0,"compatible anchor stable")
		var result=s.action("bind","Material",.999)
		ck(result.get("bound",false) and s.g.party[1].id=="AWE-010" and s.g.party[1].moves.has("Chromatic Sweep"),"field relationship produces distinct team option")
		ck(result.xp==5 and s.g.research["AWE-010"].bound and s.g.research["AWE-010"].proof.field_observation,"growth and research reflect actual journey")
		var path="user://road-gold-"+entry[0]+".json";ck(s.save_case(path),"save first field relationship")
		var restored=State.new();ck(restored.load_case(path) and restored.g.party.size()==2 and restored.g.fieldReadings["road:wild10"].used,"reload preserves earned partner and preparation")
	print("CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
