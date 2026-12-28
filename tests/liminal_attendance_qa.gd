extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool, title:String):
 if ok:print("PASS "+title)
 else:failures+=1;push_error("FAIL "+title)
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 s.g.flags.register=true
 ck(s.has_method("attendance_objective"),"first quest has a single canonical objective")
 if not s.has_method("attendance_objective"):quit(1);return
 ck("clock" in s.attendance_objective().to_lower(),"registered recruit is directed to clock")
 s.g.x=13;s.g.y=7;s.interact("story-punchclock")
 ck("mail" in s.attendance_objective().to_lower(),"mail is next after clock")
 s.g.x=2;s.g.y=5;s.interact("story-quality-misdirected-mail")
 ck("vale" in s.attendance_objective().to_lower(),"briefing after both clues")
 s.visit("orientation");s.g.x=10;s.g.y=5;s.interact("briefing")
 s.g.x=14;s.g.y=5;s.interact("call");s.choose_orientation_response("ground")
 s.g.x=4;s.g.y=5;s.interact("story-notice")
 s.g.x=10;s.g.y=5
 var response=s.interact("briefing")
 ck(response.get("attendance_followup",false),"completed emergency leads directly to case decision")
 ck(s.field_objectives().any(func(o):return o.id=="briefing"),"do not send player to the lab before filing")
 ck(s.orientation_details().can_file,"all three clues enable filing")
 var lab=s.map_data().doors.filter(func(d):return d.to=="lab")[0]
 ck(not s.door_open(lab) and s.route(Vector2i(lab.x,lab.y)).is_empty(),"lab cannot bypass the first file")
 var decision=s.resolve_orientation_debrief("witness")
 ck(decision.ok and decision.pages.any(func(p):return "search" in p.text.to_lower()),"filing establishes a concrete search for June")
 ck("lab" in s.attendance_objective().to_lower() and s.door_open(lab),"filed case advances to lab")
 ck(s.save_case("user://liminal-attendance.json"),"save completed case")
 var restored=State.new()
 ck(restored.load_case("user://liminal-attendance.json") and restored.g.orientationDebrief=="witness","completion is retained")
 quit(1 if failures else 0)
