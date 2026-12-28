extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road")
 var before=s.g.duplicate(true);var p=s.missing_room_progress()
 ck(p.stage=="locate" and "Twelve Pines" in p.next and s.g==before,"actual field assignment, projection read-only")
 s.visit("motel");ck("Mara" in s.main_assignment().description,"journal and current room direct player to Mara")
 s.evidence("clerk");ck(s.missing_room_progress().stage=="records" and "register" in s.missing_room_progress().next.to_lower(),"register follows witness")
 s.evidence("register");s.visit("hall");ck("radio" in s.missing_room_progress().next.to_lower(),"radio after register")
 var point=s.map_data().points.filter(func(a):return a.id=="broadcastClue")[0];s.g.x=point.x;s.g.y=point.y
 var result=s.interact("broadcastClue")
 ck(s.flag("roomAccess") and result.get("theory","")=="00-13","third observation actually opens real threshold, offers case board")
 ck(s.missing_room_progress().stage=="threshold" and "Room XIII" in s.missing_room_progress().next and "optional" in s.missing_room_progress().next.to_lower(),"main path and optional experiments both clear")
 s.visit("thirteen");ck("Noor" in s.main_assignment().description,"dossier locates missing witness")
 s.g.flags.spoke=true;ck(s.missing_room_progress().stage=="carrier","witness advances to interference not report")
 s.g.flags.boss=true;ck(s.missing_room_progress().stage=="decision","battle advances to guests' safety choice")
 s.g.flags.resolved=true;s.g.decision="protect";s.visit("motel")
 var clerk=s.map_data().points.filter(func(a):return a.id=="clerk")[0];s.g.x=clerk.x;s.g.y=clerk.y
 var returned=s.interact("clerk");ck(returned.get("pages",[]).any(func(v):return "radio" in str(v.text).to_lower()),"return to Mara gets truthful aftermath without optional witness quest")
 ck(s.missing_room_progress().stage=="report" and "Certification" in s.missing_room_progress().next,"actual report remains pending")
 ck(not s.g.witnessCase.reported,"main case reassurance never claims private witness authorization")
 s.g.flags.certification=true;s.g.completed=true
 ck(s.missing_room_progress().stage=="closed" and "safe" in s.missing_room_progress().next.to_lower(),"completed case displays human outcome")
 print("MISSING ROOM FLOW failures ",fails);quit(1 if fails else 0)
