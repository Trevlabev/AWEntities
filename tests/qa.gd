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
	var s=State.new();s.set_ecology_enabled(false)
	check(s.data.maps.size()==34 and s.data.maps.has("interstice") and s.data.maps.has("dark_lost_property") and s.data.maps.has("listening_gorge") and s.data.maps.has("listening_vault") and s.data.entities.size()==151,"recovered reference, guest rooms, expeditions, listening house and Interstice maps")
	for id in s.data.maps:
		var node=load("res://scenes/Map_"+id+".tscn").instantiate()
		check(node.get_node("Ground") is TileMapLayer and node.get_node("Ground").get_used_cells().size()==int(s.data.maps[id].width*s.data.maps[id].height),"actual editable scene "+id)
		node.free()
	var fixtures=JSON.parse_string(FileAccess.get_file_as_string("res://data/parity.json"))
	for f in fixtures:
		s.new_case();s.choose(f.starter);s.begin_battle("AWE-010","training","Harmonic Chamber",true)
		for row in f.states:
			s.action("move",row.action)
			check(int(s.g.party[0].hp)==int(row.ally) and (s.g.battle.enemy.hp if s.g.battle!=null else null)==row.enemy and (s.g.battle.turn if s.g.battle!=null else null)==row.turn and s.g.credits==row.credits and s.flag("training")==row.training,"reference turn "+f.starter+" "+row.action)
	s.new_case();s.set_ecology_enabled(false);check(visit(s,"register").kind=="registration" and s.register_recruit("Recruit").ok and s.flag("register"),"actual signed register")
	visit(s,"story-punchclock");visit(s,"story-quality-misdirected-mail");go(s,Vector2i(18,6));check(s.g.map=="orientation" and s.elevator_in_transit(),"native scene portal");check(s.complete_elevator(),"actual elevator arrival");visit(s,"briefing");visit(s,"call");check(s.choose_orientation_response("ground").ok,"actual orientation response");visit(s,"story-notice");visit(s,"briefing");check(s.resolve_orientation_debrief("witness").ok,"file June search");go(s,Vector2i(18,6));check(s.g.map=="lab" and s.lab_intro_pending(),"orientation gate");check(s.complete_lab_intro(),"actual lab reveal")
	visit(s,"starter4");check(s.choose("AWE-004"),"native partner selection");visit(s,"training");fight(s);check(s.flag("training"),"training flag")
	visit(s,"heal");visit(s,"rival");fight(s);check(s.flag("rival"),"rival flag");go(s,Vector2i(18,6));visit(s,"deploy");go(s,Vector2i(18,6));check(s.g.map=="road","field deployment")
	visit(s,"wild10");s.action("move","Observe");s.action("move","Reconcile");check(s.action("bind","Material",0.0).get("bound",false),"earned second partner for the field");
	check(not s.valid_cell(Vector2i(4,14),s.map_data()) and s.valid_cell(Vector2i(12,14),s.map_data()),"actual creek/bridge collision")
	visit(s,"mile-zero");visit(s,"mile-receiver");visit(s,"mile-culvert");go(s,Vector2i(10,2));visit(s,"mile-survey");go(s,Vector2i(10,18));visit(s,"mile-zero");check(s.flag("mileFiled"),"connected native Mile Zero")
	go(s,Vector2i(22,4));visit(s,"story-keyrack");check(s.g.observations.has("story-keyrack") and s.g.evidence.is_empty(),"independent environmental observation")
	visit(s,"clerk");visit(s,"registerClue");go(s,Vector2i(18,6));visit(s,"broadcastClue");check(s.flag("roomAccess"),"canonical three-record threshold")
	go(s,Vector2i(18,6));visit(s,"occupant");
	for row in [["inez","letter"],["inez","future"],["cal","signal"],["cal","silence"]]:
		visit(s,row[0]);check(s.commit_witness_interview(row[0],row[1]).pages.size()>0,"witness response")
	visit(s,"benediction");fight(s);check(s.flag("boss"),"native boss encounter")
	visit(s,"resolve");check(s.resolve("protect"),"sanctuary decision");go(s,Vector2i(1,6));go(s,Vector2i(1,6));visit(s,"clerk");check(s.acknowledge_liminal("mara"),"Mara knows");visit(s,"return-radio");check(s.g.completed and s.flag("certification"),"native motel chapter certification")
	check(s.save_case("user://qa-native.json"),"native atomic save");var restored=State.new();check(restored.load_case("user://qa-native.json") and restored.g.completed and restored.g.observations.has("story-keyrack"),"native restore exact committed event")
	print("CHECKS: ",n);quit(1 if failed else 0)
