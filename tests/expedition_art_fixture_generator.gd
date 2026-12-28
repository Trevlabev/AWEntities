extends SceneTree
const State=preload("res://scripts/State.gd")
func go(s,target:Vector2i):
 var r=s.route(target);assert(not r.is_empty())
 for d in r.steps:assert(s.step(d.x,d.y))
func look(s,id:String):
 var p=s.map_data().points.filter(func(a):return a.id==id)[0];go(s,Vector2i(p.x,p.y));return s.interact(id)
func door(s,id:String):
 var p=s.map_data().doors.filter(func(a):return a.to==id)[0];go(s,Vector2i(p.x,p.y));assert(s.g.map==id)
func record(s,name:String):
 assert(s.save_case(OS.get_environment("FIXTURES")+"/"+name+".json"))
func _initialize():
 var s=State.new();s.choose("AWE-004");s.g.flags.register=true;s.g.flags.orientation=true;s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true;s.visit("expedition");s.g.x=6;s.g.y=6;s.g.name="Recruit"
 assert(s.enter_realm("astral").ok);record(s,"01-approach")
 look(s,"astral-approach-west");look(s,"astral-approach-east");look(s,"traversal-astral-approach");assert(s.establish_traversal("astral-approach-span","partner",0))
 door(s,"astral");look(s,"astral-west");record(s,"02-crossing-west")
 look(s,"astral-east");door(s,"astral_vault");look(s,"astral-june");record(s,"03-heart")
 look(s,"astral-heart");assert(s.complete_astral("listen").ok)
 door(s,"astral");door(s,"expedition");look(s,"realm-dark");assert(s.enter_realm("dark").ok)
 look(s,"dark-phone");record(s,"04-street")
 look(s,"dark-ticket");door(s,"dark_station");look(s,"dark-board");record(s,"05-station")
 look(s,"dark-june");door(s,"dark_platform");look(s,"dark-signal");record(s,"06-platform")
 look(s,"dark-speaker");assert(s.resolve_dark("silence").ok);record(s,"07-resolved")
 door(s,"dark_station");door(s,"dark_street");door(s,"expedition");record(s,"08-reunion")
 quit()
