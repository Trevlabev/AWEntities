extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var s=State.new();s.g.flags.register=true
 s.g.x=13;s.g.y=7;s.interact("story-punchclock")
 s.g.x=2;s.g.y=5;s.interact("story-quality-misdirected-mail")
 s.visit("orientation");s.g.x=10;s.g.y=5;s.interact("briefing")
 s.g.x=14;s.g.y=5;s.interact("call");s.choose_orientation_response("ground")
 s.g.x=4;s.g.y=5;s.interact("story-notice");s.g.x=10;s.g.y=5;s.interact("briefing")
 ck(s.main_assignment().title=="The Missing Attendance","unfiled first case does not describe compatibility as active")
 s.resolve_orientation_debrief("witness");s.visit("lab")
 ck(s.has_method("lab_intro_pages"),"lab has state-aware handoff dialogue")
 if s.has_method("lab_intro_pages"):
  var pages=s.lab_intro_pages()
  ck("June" in pages[0].text and "partner" in pages[0].text,"lab scene explicitly explains why the new partner matters to June search")
 ck("partner" in s.room_objective().to_lower(),"lab objective states next action without separate HUD authority")
 s.choose("AWE-004")
 ck("vale" in s.room_objective().to_lower() and "training" in s.room_objective().to_lower(),"partner committed; guide leads to actual instructor")
 s.g.flags.training=true
 ck("rhea" in s.room_objective().to_lower(),"training hands off to Rhea")
 s.g.flags.rival=true;s.visit("operations");s.g.x=9;s.g.y=5
 var officer=s.map_data().points.filter(func(p):return p.id=="deploy")[0]
 s.g.x=int(officer.x);s.g.y=int(officer.y)+1
 var dispatch=s.interact("deploy")
 ck(dispatch.pages.any(func(p):return "twelve pines" in p.text.to_lower() and "June" in p.text),"dispatcher explicitly distinguishes the investigation and June’s search")
 ck(dispatch.pages.any(func(p):return "north" in p.text.to_lower() and "twelve pines" in p.text.to_lower()),"dispatcher gives ordered directions")
 ck("Twelve Pines" in s.room_objective() and s.june_search_details().stage=="awaiting_route","first chapter precedes the blocked expedition")
 quit(1 if failures else 0)
