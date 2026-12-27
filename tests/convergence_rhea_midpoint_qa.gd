extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	for choice in ["secure","understand","uncertain"]:
		var s=State.new();s.choose("AWE-004");s.visit("hall");s.g.x=16;s.g.y=7;s.g.flags.deployed=true
		ck(not s.point_available("rhea-midpoint") and not s.resolve_rhea_midpoint(choice).get("ok",false),"cannot approach before evidence")
		s.evidence("clerk");s.evidence("register");s.evidence("broadcast")
		var r=s.interact("rhea-midpoint")
		ck(r.kind=="rheaMidpoint" and r.pages.size()==3,"actual midpoint conversation")
		ck(not s.resolve_rhea_midpoint("invalid").get("ok",false),"unknown response rejected")
		r=s.resolve_rhea_midpoint(choice)
		ck(r.get("ok",false) and s.g.midpointChoice==choice and r.pages.size()==2,"distinct response retained "+choice)
		ck(not s.resolve_rhea_midpoint(choice).get("ok",false),"choice cannot duplicate")
		var path="user://midpoint-"+choice+".json";ck(s.save_case(path),"save choice")
		var x=State.new();ck(x.load_case(path) and x.g.midpointChoice==choice,"restore choice")
		x.visit("thirteen");x.g.x=14;x.g.y=4;x.g.flags.spoke=true
		r=x.interact("benediction");ck(r.kind=="battle" and r.pages.any(func(p):return p.text.contains(x.midpoint_definition.choices[choice].boss)),"specific committed choice changes climax dialogue")
	quit(1 if fails else 0)
