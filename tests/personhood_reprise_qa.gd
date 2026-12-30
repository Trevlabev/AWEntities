extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func near(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func look(s,id:String)->Dictionary:
 if not near(s,id):ck(false,"reach "+id);return {}
 return s.interact(id)
func door(s,to:String):
 for d in s.map_data().doors:
  if d.to!=to:continue
  var route=s.route(Vector2i(d.x,d.y))
  for step in route.steps:s.step(step.x,step.y)
  ck(s.g.map==to,"walk to "+to);return
 ck(false,"door "+to)
func run():
 var s=State.new();s.set_ecology_enabled(false)
 var prologue=JSON.parse_string(FileAccess.get_file_as_string("res://data/prologue.json"))
 ck(prologue[0].speaker=="ADRIAN MERCER" and "Adrian Mercer" in prologue[0].text,"named first speaker in actual prologue")
 ck(s.personhood_topics("register").is_empty(),"intake priority")
 var register=s.field_points().filter(func(p):return p.id=="register")[0]
 ck(register.label=="ADRIAN MERCER","actual map intake label")
 for pair in [["personnel-staff-one","NADIA BELL"],["personnel-staff-two","ELI CARVER"]]:
  var points=s.field_points().filter(func(p):return p.id==pair[0])
  ck(points.size()==1 and points[0].label==pair[1],"named staff point "+pair[1])
  var result=look(s,pair[0])
  ck(result.get("pages",[]).size()>0 and result.pages[0].speaker==pair[1],"actual selected staff speaker "+pair[1])
 look(s,"register")
 var result=s.register_recruit("Marlow")
 ck(result.ok and result.pages[0].speaker=="ADRIAN MERCER" and "June" in result.pages[0].text,"actual registration introduces Mercer and personal stakes")
 ck(s.personhood_topics("register").any(func(t):return t.id=="officer_intake_revisit"),"intake revisitable after registration")
 look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator")
 result=look(s,"briefing")
 ck(result.pages[0].speaker.contains("VALE") and "June was training with Rhea" in result.pages[0].text and result.pages.any(func(p):return p.speaker.contains("VALE") and "chair was empty" in str(p.text)),"ordinary path uses Vale briefing and the actual recorded discrepancy")
 look(s,"call");ck(s.choose_orientation_response("ground").ok,"ground");look(s,"story-notice");look(s,"briefing")
 result=s.resolve_orientation_debrief("witness")
 ck(result.ok and "Two independent records" in result.pages[0].text,"revised mandatory debrief")
 door(s,"lab")
 var pages=s.lab_intro_pages()
 ck("favorite part" in pages[0].text and "fascinating" in pages[1].text and "Honestly" in pages[2].text,"Vale lab introduction reauthored")
 ck(s.complete_lab_intro(),"lab completion")
 ck(look(s,"starter4").kind!="battle" and s.choose("AWE-004"),"voluntary partner")
 look(s,"training")
 for move in ["Observe","Reconcile","Guard"]:ck(s.action("move",move).ok,"training "+move)
 ck(s.action("calibrate","complete").get("training_calibrated",false),"actual training resolution")
 result=look(s,"training")
 ck(result.pages[0].text.contains("matters much more"),"revised training debrief")
 print("PERSONHOOD REPRISE ",checks," checks; ",failures," failures")
 quit(1 if failures else 0)
