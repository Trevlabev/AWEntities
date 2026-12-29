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
	var s=State.new()
	ck(s.habitat_point().is_empty(),"no manifestations before deployment")
	look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration")
	look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator");look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"choose grounding");look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"file June search");door(s,"lab");ck(s.complete_lab_intro(),"lab reveal")
	look(s,"starter4");ck(s.choose("AWE-004"),"voluntary partner");look(s,"training")
	for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"actual practice "+move)
	ck(s.action("calibrate","complete").get("training_calibrated",false),"nonviolent lesson")
	look(s,"heal");look(s,"rival");if not fight(s,"rival"):quit(1);return
	look(s,"rival");ck(s.resolve_rhea_motivation("help").ok,"actual personal motivation")
	door(s,"operations");look(s,"deploy");door(s,"road")
	ck(s.flag("deployed") and s.habitat_point().is_empty(),"door arrival does not roll")
	ck(s.save_case("user://habitat-road-entry.json"),"actual unmodified road entry record")
	var original_points=s.map_data().points.duplicate(true)
	var old=s.g.duplicate(true);old.erase("ecology")
	var f=FileAccess.open("user://habitat-legacy.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":old}));f.close()
	var migrated=State.new();ck(migrated.load_case("user://habitat-legacy.json") and migrated.g.ecology.enabled and migrated.g.ecology.regions.is_empty(),"legacy record additive ecology migration")
	ck(migrated.g.party[0].specimen_id==s.g.party[0].specimen_id,"migration preserves earned partner identity")
	ck(migrated.save_case("user://habitat-legacy.json") and FileAccess.file_exists("user://habitat-legacy.json.pre-habitat-ecology"),"old bytes preserved")
	# Ordinary committed movement, not direct spawns or direct battle setup.
	# The controlled seed exercises reproducibility; the actual fixture above
	# uses the production seed, unchanged, for interface acceptance.
	s.g.ecology=State.Ecology.fresh(441)
	var original=s.position()
	var bad=s.g.ecology.duplicate(true)
	ck(not s.step(0,0) and s.g.ecology==bad,"failed movement does not advance ecology")
	var seen_steps=0
	for attempt in range(110):
		if not s.habitat_point().is_empty():break
		var moved=false
		for dir in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if attempt%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
			var pos=s.position()+dir
			if not s.door_at(pos).is_empty() or not s.point_at(pos).is_empty() or not s.valid_cell(pos,s.map_data()):continue
			if s.step(dir.x,dir.y):moved=true;seen_steps+=1;break
		if not moved:break
		if seen_steps<8:ck(s.habitat_point().is_empty(),"minimum walked steps before spawn")
	var spawn=s.habitat_point()
	ck(not spawn.is_empty() and seen_steps>=8,"actual walks generate optional manifestation")
	if spawn.is_empty():quit(1);return
	ck(s.map_data().points==original_points,"no static world registry changed")
	ck(s.point_at(Vector2i(spawn.x,spawn.y))==spawn,"native point resolves visible spawned species")
	ck(s.local_map_details().points.any(func(p):return p.id==spawn.id),"actual survey includes spawned field point")
	ck(s.save_case("user://habitat-spawn.json"),"persist physical spawn")
	var restored=State.new()
	ck(restored.load_case("user://habitat-spawn.json") and restored.habitat_point()==spawn,"exact species and cell survive reload")
	s=restored
	ck(s.set_ecology_enabled(false) and s.habitat_point().is_empty(),"opt-out hides optional spawn only")
	ck(s.map_data().points==original_points,"authored encounters unchanged by opt-out")
	ck(s.set_ecology_enabled(true) and s.habitat_point()==spawn,"re-enable same spawn, no reroll")
	ck(go(s,Vector2i(spawn.x,spawn.y)),"ordinary route to optional spawn")
	ck(s.nearby(spawn.id),"interaction distance enforced")
	var reading=s.read_field_phenomenon(spawn.id)
	ck(reading.get("ok",false) and s.g.research[spawn.entity].proof.field_observation,"actual regional observation")
	var xp=s.g.party[0].xp
	ck(s.read_field_phenomenon(spawn.id).is_empty() and s.g.party[0].xp==xp,"same manifestation cannot farm observation")
	ck(s.save_case("user://habitat-observed.json"),"persist observation")
	ck(restored.load_case("user://habitat-observed.json") and restored.field_phenomenon_details(spawn.id).recorded,"observation survives reload")
	ck(s.interact(spawn.id).get("kind")=="battle" and s.g.battle.enemy.id==spawn.entity,"approach commits actual species encounter")
	ck(s.g.ecology.regions.road.spawn==null and s.g.ecology.regions.road.cooldown==12,"approach consumes one spawn")
	ck(s.interact(spawn.id).is_empty(),"no duplicate encounter while active")
	ck(s.save_case("user://habitat-active.json") and restored.load_case("user://habitat-active.json"),"active dynamic battle persists")
	var binding=""
	match str(spawn.entity):
		"AWE-010":
			ck(s.g.battle.observed,"outline preparation retained");ck(s.action("move","Reconcile").ok,"reconcile outlined creature");binding="Material"
		"AWE-013":ck(s.g.battle.scanned,"network preparation retained");binding="Material"
		"AWE-028":ck(s.g.battle.guard,"trust preparation retained");binding="Standard"
	ck(not binding.is_empty() and s.bind_chance(binding)==1.0,"actual phenotype-specific binding")
	var bound=s.action("bind",binding,.999)
	ck(bound.get("bound",false) and s.g.party.size()==2 and s.g.party[1].id==spawn.entity,"actual optional encounter becomes owned specimen")
	ck(s.save_case("user://habitat-bound.json") and restored.load_case("user://habitat-bound.json") and restored.g.party[1].specimen_id==s.g.party[1].specimen_id,"captured specimen identity and cooldown persist")
	for k in range(12):
		var moved=false
		for dir in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if k%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
			var pos=s.position()+dir
			if s.door_at(pos).is_empty() and s.point_at(pos).is_empty() and s.valid_cell(pos,s.map_data()) and s.step(dir.x,dir.y):moved=true;break
		ck(moved and s.habitat_point().is_empty(),"committed cooldown blocks spawn")
	ck(s.g.ecology.regions.road.cooldown==0,"cooldown counts actual movement")
	ck(s.map_data().points==original_points,"all story encounters still present")
	print("HABITAT INTEGRATION CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
