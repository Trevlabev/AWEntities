extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func check(ok:bool,msg:String):
	if ok:print("PASS "+msg)
	else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func near(s,id):
	var p=s.map_data().points.filter(func(v):return v.id==id)[0]
	s.g.x=int(p.x)-1;s.g.y=int(p.y)
func exit_room(s):
	var d=s.map_data().doors[0]
	s.g.x=int(d.x);s.g.y=int(d.y)-1
	check(s.step(0,1),"actual room threshold traversed")
func run():
	var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("guest04")
	near(s,"story-guest-four-case")
	check(not s.place_attachment_card(),"cannot rearrange undiscovered postcard")
	near(s,"story-guest-four-card");s.interact("story-guest-four-card")
	near(s,"story-guest-four-case");var r=s.interact("story-guest-four-case")
	check(r.kind=="attachmentTrial" and s.attachment_status()=="unseen","both physical objects required")
	check(s.place_attachment_card() and s.attachment_status()=="placed","explicit placement commits")
	check(not s.place_attachment_card(),"no duplicate placement")
	near(s,"story-guest-four-card");r=s.interact("story-guest-four-card")
	check(s.attachment_status()=="placed" and r.message.contains("empty"),"cannot file without leaving and returning")
	exit_room(s);check(s.attachment_status()=="left","crossing threshold marks displaced test")
	var path="user://attachment.json";check(s.save_case(path),"save test in transit")
	var other=State.new();check(other.load_case(path) and other.attachment_status()=="left","restore displacement history")
	other.visit("guest04");check(other.attachment_status()=="returned","return reveals restoration")
	near(other,"story-guest-four-card");r=other.interact("story-guest-four-card");check(other.attachment_status()=="filed" and r.pages.size()>=2,"actual comparison files emotional evidence")
	check(other.save_case(path),"persist filed evidence")
	var again=State.new();check(again.load_case(path) and again.attachment_status()=="filed","restore completed test")
	again.g.attachmentTrial="invalid";again.save_case(path);check(not State.new().load_case(path),"reject corrupted trial status")
	quit(1 if fails else 0)
