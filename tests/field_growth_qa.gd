extends SceneTree
const State=preload("res://scripts/State.gd")
var f=0
func ck(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:f+=1;push_error("FAIL "+msg)
func _initialize():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=15;s.g.y=9;var xp=s.g.party[0].xp
	ck(s.establish_traversal("service-cut","partner",0) and s.g.party[0].xp==xp+4,"real field partnership earns growth rather than grinding")
	ck(not s.establish_traversal("service-cut","partner",0) and s.g.party[0].xp==xp+4,"cannot farm the same passage")
	s.visit("guest04");s.g.x=12;s.g.y=6;s.interact("story-guest-four-card");s.g.x=5;s.g.y=6;s.interact("story-guest-four-case");ck(s.place_attachment_card(),"actual controlled placement")
	s.visit("hall");s.visit("guest04");s.g.x=12;s.g.y=6;s.interact("story-guest-four-card");ck(s.g.attachmentTrial=="filed" and s.g.party[0].xp==xp+8,"actual evidence resolution earns additional partner growth")
	s.interact("story-guest-four-card");ck(s.g.party[0].xp==xp+8,"filed evidence cannot be farmed")
	quit(1 if f else 0)
