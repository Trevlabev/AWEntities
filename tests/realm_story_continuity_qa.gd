extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i):
 var r=s.route(target)
 if r.is_empty():ck(false,"walk to "+str(target)+" "+s.g.map);return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func door(s,to):
 var d=s.map_data().doors.filter(func(v):return v.to==to)[0]
 return go(s,Vector2i(d.x,d.y)) and s.g.map==to
func look(s,id):
 var p=s.map_data().points.filter(func(v):return v.id==id)[0]
 if go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func run():
 var s=State.new();s.set_ecology_enabled(false);s.choose("AWE-004");s.g.flags.deployed=true;s.visit("expedition");s.g.x=12;s.g.y=12
 ck(s.room_objective().contains("June"),"first hub visit identifies missing recruit")
 look(s,"realm-astral");ck(s.enter_realm("astral").ok,"Astral launch")
 look(s,"astral-approach-west");look(s,"astral-approach-east")
 look(s,"traversal-astral-approach");s.establish_traversal("astral-approach-span","partner",0)
 ck(door(s,"astral"),"cross actual bridge")
 look(s,"astral-west");look(s,"astral-east");ck(door(s,"astral_vault"),"enter Heart")
 look(s,"astral-heart");ck(s.complete_astral("listen").ok,"record ticket")
 ck(door(s,"astral"),"return to Crossing")
 ck(s.room_objective().contains("south"),"after ticket the Crossing guides south, not north")
 ck(door(s,"expedition"),"return to hub")
 ck(s.room_objective().contains("11:17") and s.room_objective().contains("Dark Place"),"ticket explicitly directs next expedition")
 look(s,"realm-dark");ck(s.enter_realm("dark").ok,"Dark entry")
 look(s,"dark-phone");look(s,"dark-ticket");ck(door(s,"dark_station"),"station")
 look(s,"dark-board");look(s,"dark-june");ck(door(s,"dark_platform"),"platform")
 look(s,"dark-signal");look(s,"dark-speaker");ck(s.resolve_dark("silence").ok,"resolve speaker")
 ck(door(s,"dark_station"),"return through station")
 ck(s.room_objective().contains("south"),"after rescue station guides south")
 ck(door(s,"dark_street"),"return through street")
 ck(s.room_objective().contains("south"),"after rescue street guides south")
 ck(door(s,"expedition"),"return from Dark Place")
 look(s,"realm-june-return");ck(s.room_objective().contains("safe"),"reunited objective no longer directs rescue")
 var guide=look(s,"realm-guide")
 ck(str(guide.pages).contains("safe"),"technician acknowledges rescue")
 look(s,"realm-astral");var r=s.enter_realm("astral")
 ck(r.ok and str(r.pages).contains("safely back") and not str(r.pages).contains("I'm on the landing"),"revisit does not replay distressed June")
 ck(not s.point_available("astral-guide") and not s.point_available("astral-june"),"no old Astral apparition after rescue")
 ck(s.save_case("user://story-continuity.json") and State.new().load_case("user://story-continuity.json"),"story round trip")
 # Dark-first remains legitimate: saved rescue must not block the Astral
 # investigation or resurrect June as a distressed speaker.
 var q=State.new();q.set_ecology_enabled(false);q.choose("AWE-004");q.g.flags.deployed=true;q.visit("expedition");q.g.x=12;q.g.y=12
 look(q,"realm-dark");ck(q.enter_realm("dark").ok,"Dark-first entry")
 look(q,"dark-phone");look(q,"dark-ticket");ck(door(q,"dark_station"),"Dark-first station")
 look(q,"dark-board");look(q,"dark-june");ck(door(q,"dark_platform"),"Dark-first platform")
 look(q,"dark-signal");look(q,"dark-speaker");ck(q.resolve_dark("silence").ok,"Dark-first rescue")
 ck(door(q,"dark_station") and door(q,"dark_street") and door(q,"expedition"),"Dark-first return")
 look(q,"realm-june-return");look(q,"realm-astral");ck(q.enter_realm("astral").ok,"post-rescue investigation")
 look(q,"astral-approach-west");look(q,"astral-approach-east");look(q,"traversal-astral-approach")
 ck(q.establish_traversal("astral-approach-span","partner",0) and door(q,"astral"),"post-rescue bridge")
 look(q,"astral-west");look(q,"astral-east");ck(door(q,"astral_vault"),"post-rescue heart")
 r=look(q,"astral-heart");ck(r.kind=="astralHeart" and r.message.contains("June made it home"),"post-rescue heart is evidence not crisis")
 r=q.complete_astral("return");ck(r.ok and str(r.pages).contains("made it home") and q.flag("astralFiled"),"post-rescue trace files without reviving June")
 ck(q.save_case("user://dark-first.json") and State.new().load_case("user://dark-first.json"),"both outcomes restore")
 quit(1 if fails else 0)
