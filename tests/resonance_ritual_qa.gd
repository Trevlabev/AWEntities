extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
	var s=State.new();s.choose("AWE-004");s.g.x=12;s.g.y=8
	check(not s.ritual_choice("clock",0).ok,"unobserved object cannot be bound")
	var result=s.interact("story-punchclock")
	check(result.has("observation") and not result.has("artifact"),"before training only ordinary observation is available")
	s.g.flags.training=true;s.g.flags.deployed=true
	result=s.interact("story-punchclock")
	check(result.artifact=="clock","actual observed clock offers noncombat ritual after training")
	var party=s.g.party.duplicate(true);var anchors=s.g.anchors.duplicate(true);var credits=s.g.credits
	check(not s.ritual_choice("clock",2).advanced and s.g.rituals.is_empty(),"wrong procedure changes neither ritual nor inventory")
	check(s.ritual_choice("clock",0).advanced,"observe duplicate record")
	s.g.x=11;check(not s.ritual_choice("clock",1).ok,"ritual requires actual adjacent object")
	s.g.x=12;check(s.ritual_choice("clock",1).advanced,"align both observed dates")
	check(s.ritual_choice("clock",2).bound and s.g.credits==credits+10 and s.g.party==party and s.g.anchors==anchors,"ritual binds relation, not creature, consumes no combat anchor")
	check(not s.ritual_choice("clock",2).ok and s.g.credits==credits+10,"reward awarded exactly once")
	s.visit("road");s.g.x=26;s.g.y=6;check(not s.use_artifact("clock").ok,"consultation cannot bypass required receiver reading")
	s.g.x=7;s.g.y=8;s.interact("mile-zero");s.g.x=26;s.g.y=6;result=s.interact("mile-receiver")
	check(result.artifact_use=="clock" and s.flag("mileReceiver"),"actual field receiver exposes contextual artifact use")
	check(s.use_artifact("clock").ok and s.g.credits==credits+18 and s.g.research["AWE-037"].proof.temporal_trace,"recorded trace yields one-time field research and requisition credit")
	check(not s.use_artifact("clock").ok and s.g.credits==credits+18 and not s.flag("mileFiled"),"no repeated reward or fabricated case completion")
	var path="user://resonance-ritual.json";check(s.save_case(path),"save relationship")
	var r=State.new();check(r.load_case(path) and r.g.rituals.clock.bound and r.g.rituals.clock.traced and not r.artifact_details("clock").can_use,"restore exact relation trace and no repeat")
	print("RITUAL QA FAILURES ",failures);quit(1 if failures else 0)
