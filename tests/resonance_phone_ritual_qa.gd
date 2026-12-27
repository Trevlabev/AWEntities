extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.register=true;s.g.flags.orientation=true;s.g.flags.training=true;s.g.flags.deployed=true
	s.visit("reception");s.g.x=13;s.g.y=7;s.interact("story-punchclock");s.g.x=2;s.g.y=5;s.interact("story-quality-misdirected-mail")
	s.visit("orientation");s.g.x=14;s.g.y=5;s.interact("call")
	check(not s.ritual_choice("phone",0).ok,"phone relation requires a consent-led attendance record")
	s.g.x=10;s.g.y=5;s.resolve_orientation_debrief("witness");s.g.x=14;s.g.y=5
	var result=s.interact("call");check(result.get("artifact","")=="phone","filed investigation exposes the phone-specific noncombat ritual")
	var anchors=s.g.anchors.duplicate(true);var party=s.g.party.duplicate(true);var credits=s.g.credits
	if not s.artifact_details("phone").is_empty():
		check(not s.ritual_choice("phone",0).advanced,"unjustified ritual choice is reversible")
		check(s.ritual_choice("phone",1).advanced,"recognize voice is not identity")
		check(s.ritual_choice("phone",0).advanced,"retain both conflicting times")
		check(s.ritual_choice("phone",2).bound,"attest a relation without removing the physical phone")
	else:check(false,"second authored artifact exists")
	check(s.g.anchors==anchors and s.g.party==party and int(s.g.credits)==int(credits)+10,"second ritual preserves entity and anchor inventory")
	s.visit("hall");s.g.x=6;s.g.y=5
	check(not s.use_artifact("phone").ok,"cannot consult the phone relation before the recording is found")
	s.evidence("clerk");s.evidence("register");result=s.interact("broadcastClue")
	check(result.get("artifact_use","")=="phone","recording exposes second contextual field use")
	result=s.use_artifact("phone")
	check(result.ok and s.g.research.get("AWE-063",{}).get("proof",{}).get("voice_trace",false),"recorded relation yields distinct actual field evidence")
	check(not s.use_artifact("phone").ok and s.g.credits==credits+18,"field use reward commits once")
	var path="user://phone-ritual-qa.json";check(s.save_case(path),"save second relation")
	var restored=State.new();check(restored.load_case(path) and restored.g.rituals.get("phone",{}).get("traced",false),"restore second relation without affecting clock")
	quit(1 if fails else 0)
