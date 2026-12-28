extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg:String):
 if v:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var shots=JSON.parse_string(FileAccess.get_file_as_string("res://data/opening.json"))
 var total=0.0
 for x in shots:total+=float(x.duration)
 ck(shots[0].kind=="motel_night" and total<=20.0,"cold open shows the incident before recruitment and lasts no more than 20 seconds")
 var lines=JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue.json"))
 ck(lines.size()<=3,"control handoff after at most three directed lines")
 var s=State.new()
 ck(s.map_data().points.any(func(p):return p.id=="rhea-reception"),"Rhea becomes a real accessible field character")
 ck(s.has_method("choose_reception_clock"),"clock choice is actual State procedure")
 if not s.has_method("choose_reception_clock"):quit(1);return
 for choice in ["listen","compare"]:
  var a=State.new()
  ck(not a.choose_reception_clock(choice).get("ok",false),"cannot observe clock remotely")
  a.g.x=10;a.g.y=8
  ck(a.interact("rhea-reception").get("pages",[]).size()>0,"Rhea gives a personal invitation")
  a.g.x=13;a.g.y=7
  ck(a.interact("story-punchclock").kind=="receptionClock","clock presents actual choice")
  ck(a.choose_reception_clock(choice).ok,"commit "+choice+" branch")
  ck(not a.choose_reception_clock("listen" if choice=="compare" else "compare").get("ok",false),"choice not replayable or switchable")
  if choice=="compare":
   ck(not a.g.observations.has("reception-clock-compare"),"comparison not fabricated before second source")
   a.g.x=2;a.g.y=5
   a.interact("story-quality-misdirected-mail")
   ck(a.g.observations.has("reception-clock-compare"),"real comparison at mail shelf")
  else:ck(a.g.observations.has("reception-clock-listen"),"actual rhythm observation")
  a.g.x=10;a.g.y=8
  var talk=a.interact("rhea-reception")
  ck(talk.pages.size()>0 and a.g.observations.has("reception-clock-told"),"actual return conversation records conclusion")
  ck(a.g.credits==0 and a.g.party.is_empty() and not a.flag("register"),"no fake progression or currency")
  ck(a.save_case("user://m1-"+choice+".json"),"save clock branch")
  var restored=State.new()
  ck(restored.load_case("user://m1-"+choice+".json") and restored.g.observations==a.g.observations,"reopen preserves exact observations")
  restored.g.x=7;restored.g.y=6;ck(restored.register_recruit("Avery").ok,"optional encounter cannot block registration")
  restored.visit("orientation");restored.g.x=10;restored.g.y=5
  var briefing=restored.interact("briefing")
  ck(briefing.pages[0].text.contains("clock"),"Vale acknowledges physical clue at briefing")
  ck(not restored.point_available("rhea-reception"),"Rhea does not clone after leaving reception")
 var old=State.new();old.g.x=7;old.g.y=6
 ck(old.register_recruit("Recruit").ok,"existing skip and direct registration remain valid")
 quit(1 if fails else 0)
