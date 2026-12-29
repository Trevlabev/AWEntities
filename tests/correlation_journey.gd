extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failed=0
func check(ok:bool,msg:String):
	checks+=1
	if ok:print("PASS "+msg)
	else:failed+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func walk(s,target:Vector2i)->bool:
	var r=s.route(target)
	if r.is_empty():return false
	for v in r.steps:
		if not s.step(v.x,v.y):return false
	return true
func travel(s,destinations:Array):
	for id in destinations:
		var ds=s.map_data().doors.filter(func(d):return d.to==id)
		if ds.is_empty():check(false,"missing transition "+id);return
		var d=ds[0]
		check(walk(s,Vector2i(d.x,d.y)) and s.g.map==id,"actual route into "+id)
func examine(s,id:String):
	var o=s.data.environmentStories[id]
	check(s.g.map==o.map and walk(s,Vector2i(o.x,o.y)),"actual walk to "+id)
	check(s.interact(id).has("observation"),"inspect "+id)
func run():
	var s=State.new();s.set_ecology_enabled(false)
	s.choose("AWE-004");s.g.flags.deployed=true;s.visit("archive");s.g.x=2;s.g.y=6
	examine(s,State.CORRELATION_TERMINAL);examine(s,State.CORRELATION_SOURCES.record)
	travel(s,["service","hall","motel","office","reservoir"])
	examine(s,State.CORRELATION_SOURCES.instrument)
	travel(s,["office","motel","road","clearing","relay"])
	examine(s,State.CORRELATION_SOURCES.signal)
	travel(s,["clearing","road","motel","hall","service","archive"])
	examine(s,State.CORRELATION_TERMINAL)
	check(s.correlation_status().found==3,"all three independently reached without combat")
	for claim in State.CORRELATION_SOURCES:
		check(s.link_correlation(claim,State.CORRELATION_SOURCES[claim]),"legitimate association "+claim)
	check(s.file_correlation(),"noncombat case solved")
	check(s.g.anchors.Isolation==int(s.data.initial.anchors.Isolation)+1,"one Isolation Anchor awarded")
	check(s.g.credits==30,"30 credits awarded")
	check(s.g.battle==null and s.g.evidence.is_empty(),"no forced combat or main story mutation")
	check(s.save_case("user://correlation-journey.json"),"complete journey saved")
	var r=State.new()
	check(r.load_case("user://correlation-journey.json") and r.correlation_status().filed,"complete journey restore")
	var bad=r.g.duplicate(true);bad.fieldCorrelation.links.record=State.CORRELATION_SOURCES.instrument
	var f=FileAccess.open("user://correlation-bad.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	check(not r.load_case("user://correlation-bad.json"),"duplicate evidence in saved file rejected")
	bad=s.g.duplicate(true);bad.erase("fieldCorrelation");f=FileAccess.open("user://correlation-old.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":bad}));f.close()
	check(r.load_case("user://correlation-old.json") and not r.correlation_status().filed,"legacy native save loads without corruption")
	print("CORRELATION JOURNEY CHECKS ",checks," FAILURES ",failed)
	quit(0 if failed==0 else 1)
