extends SceneTree
const State=preload("res://scripts/State.gd")
const ROOMS=["guest04","guest08","guest12"]
const RECORDS=["story-guest-four-card","story-guest-eight-tape","story-guest-twelve-bird"]
var checks=0
var failures=0
func check(ok:bool,msg:String):
	checks+=1
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
	var route=s.route(target)
	if route.is_empty():return false
	for delta in route.steps:
		if not s.step(delta.x,delta.y):return false
	return true
func door(s,id:String)->bool:
	for d in s.map_data().doors:
		if d.to==id:return go(s,Vector2i(d.x,d.y)) and s.g.map==id
	return false
func inspect(s,id:String)->Dictionary:
	for p in s.map_data().points:
		if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
	return {}
func seed_case(s):
	s.new_case();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("motel");s.g.x=2;s.g.y=6
func run():
	var s=State.new();seed_case(s)
	check(inspect(s,"clerk").kind=="dialogue" and s.g.evidence.has("clerk"),"original clerk interaction intact")
	check(door(s,"hall"),"canonical hall portal")
	for id in ROOMS:check(s.data.maps.has(id),"new canonical guest room "+id)
	if not s.has_method("witness_status") or not s.data.maps.has(ROOMS[0]):
		check(false,"connected witness narrative missing");quit(1);return
	check(not s.choose_witness("private"),"cannot select witness response remotely")
	for i in range(ROOMS.size()):
		check(door(s,ROOMS[i]),"actual walk into "+ROOMS[i])
		check(inspect(s,RECORDS[i]).has("observation"),"actual recovered object "+RECORDS[i])
		check(s.witness_status().found==i+1,"witness progression counts exact records")
		check(door(s,"hall"),"actual return to hall")
	check(s.g.evidence==["clerk"] and not s.flag("roomAccess"),"new discoveries cannot bypass original evidence")
	check(door(s,"motel"),"back to registration")
	inspect(s,"registerClue");check(door(s,"hall"),"hall route preserved")
	inspect(s,"broadcastClue");check(s.flag("roomAccess"),"original threshold prerequisites")
	check(door(s,"thirteen"),"enter canonical shelter")
	check(inspect(s,"occupant").kind=="dialogue","original occupant introduction preserved")
	check(inspect(s,"occupant").kind=="witnessChoice","actual occupant opens optional consent conversation")
	check(not s.choose_witness("invalid"),"invalid request rejected")
	check(s.choose_witness("private"),"authorized private message selected")
	check(not s.choose_witness("anonymous"),"choice immutable after dispatch")
	check(s.save_case("user://witness-test.json"),"pending delivery saved")
	var r=State.new();check(r.load_case("user://witness-test.json") and r.witness_status().choice=="private","pending message restores")
	check(door(r,"hall") and door(r,"motel"),"connected return to Mara")
	var before=r.g.credits;var a=r.g.anchors.Material
	check(inspect(r,"clerk").kind=="dialogue" and r.witness_status().reported,"one-time private delivery")
	check(r.g.credits==before+35 and r.g.anchors.Material==a+1,"equal optional requisition")
	inspect(r,"clerk");check(r.g.credits==before+35,"repeat conversation no duplicate reward")
	check(not r.flag("resolved") and not r.flag("boss"),"quest cannot resolve main encounter")
	check(r.save_case("user://witness-test.json"),"completed message saved")
	var restored=State.new();check(restored.load_case("user://witness-test.json") and restored.witness_status().reported,"completed message restored")
	# Alternate choice under the same real consent prerequisites.
	var q=State.new();seed_case(q);inspect(q,"clerk");door(q,"hall")
	for i in range(ROOMS.size()):
		door(q,ROOMS[i]);inspect(q,RECORDS[i]);door(q,"hall")
	door(q,"motel");inspect(q,"registerClue");door(q,"hall");inspect(q,"broadcastClue");door(q,"thirteen");inspect(q,"occupant");inspect(q,"occupant")
	check(q.choose_witness("anonymous"),"alternate anonymous message consent")
	door(q,"hall");door(q,"motel");var end=inspect(q,"clerk")
	check(q.witness_status().reported and q.g.credits==35 and end.kind=="dialogue","anonymous route equal outcome")
	check(q.witness_status().choice=="anonymous","alternate persistent outcome")
	print("GUEST ROOM JOURNEY CHECKS ",checks," FAILURES ",failures)
	quit(1 if failures else 0)
