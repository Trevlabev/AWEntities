extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var failed=false
func check(ok:bool,label:String):
	if not ok:push_error("FAILED: "+label);failed=true
	else:n+=1;print("PASS: "+label)
func go(s,target:Vector2i):
	var r=s.route(target)
	if r.is_empty():check(false,"route to "+str(target)+" in "+s.g.map);return
	for d in r.steps:check(s.step(d.x,d.y),"step "+s.g.map)
func visit(s,id:String)->Dictionary:
	for p in s.map_data().points:
		if p.id==id:go(s,Vector2i(p.x,p.y));return s.interact(id)
	check(false,"point "+id);return {}
func fight(s):
	var tries=0
	while s.g.battle!=null and tries<40:
		var u=s.g.party[int(s.g.active)]
		var best="Strike";var amount=-1
		for a in u.moves:
			var m=s.data.moves[a]
			if m.get("power",0)<=0:continue
			var d=s.damage(u,s.g.battle.enemy,m,s.g.battle.field)
			if d.amount>amount:amount=d.amount;best=a
		s.action("move",best)
		tries+=1
	check(tries<40,"battle resolves")
func _initialize():
	var s=State.new()
	s.new_case();check(visit(s,"register").kind=="registration" and s.register_recruit("Recruit").ok and s.flag("register"),"actual signed register")
	visit(s,"story-punchclock");visit(s,"story-quality-misdirected-mail");go(s,Vector2i(18,6));check(s.g.map=="orientation" and s.elevator_in_transit(),"native scene portal");check(s.complete_elevator(),"actual elevator arrival");visit(s,"briefing");visit(s,"call");check(s.choose_orientation_response("ground").ok,"actual orientation response");visit(s,"story-notice");visit(s,"briefing");check(s.resolve_orientation_debrief("witness").ok,"file June search");go(s,Vector2i(18,6));check(s.g.map=="lab" and s.lab_intro_pending(),"orientation gate");check(s.complete_lab_intro(),"actual lab reveal")
	visit(s,"starter4");check(s.choose("AWE-004"),"native partner selection");visit(s,"training");fight(s);check(s.flag("training"),"training flag")
	visit(s,"heal");visit(s,"rival");fight(s);check(s.flag("rival"),"rival flag");go(s,Vector2i(18,6));check(s.save_case("user://before-dispatch-fixture.json"),"save pre-dispatch checkpoint");var briefing=visit(s,"deploy");check(briefing.pages.size()>=5,"substantive briefing");check(s.save_case("user://dispatch-fixture.json"),"save real dispatch checkpoint");go(s,Vector2i(18,6));check(s.g.map=="road","field deployment")
	check(not s.valid_cell(Vector2i(4,14),s.map_data()) and s.valid_cell(Vector2i(12,14),s.map_data()),"actual creek/bridge collision")
	go(s,Vector2i(22,4));visit(s,"story-keyrack");check(s.g.observations.has("story-keyrack") and s.g.evidence.is_empty(),"independent environmental observation")
	visit(s,"clerk");visit(s,"registerClue");go(s,Vector2i(18,6));visit(s,"broadcastClue");check(s.flag("roomAccess"),"canonical three-record threshold")
	go(s,Vector2i(17,2));check(s.g.map=="guest12" and s.flag("roomAccess"),"complete native progression to Room 12")
	check(s.save_case("user://antechamber-fixture.json"),"save canonical fixture")
	print(ProjectSettings.globalize_path("user://antechamber-fixture.json"));quit(1 if failed else 0)
