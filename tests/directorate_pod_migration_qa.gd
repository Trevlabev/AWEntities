extends SceneTree
const State=preload("res://scripts/State.gd")
const Staff=preload("res://scripts/DirectorateStaff.gd")
var checks=0
func _initialize():call_deferred("run")
func ck(v,msg):
 checks+=1
 if not v:push_error(msg);quit(1);assert(v,msg)
 print("PASS ",msg)
func go(s,target:Vector2i)->bool:
 var q=s.route(target)
 if q.is_empty():return false
 for d in q.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func door(s,to:String):
 for d in s.map_data().doors:
  if d.to==to:
   ck(go(s,Vector2i(d.x,d.y)) and s.g.map==to,"actual door "+to);return
 ck(false,"door found "+to)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case()
 for starter in [["starter1","AWE-001"],["starter4","AWE-004"],["starter7","AWE-007"]]:
  var s=State.new();s.set_ecology_enabled(false)
  look(s,"register");ck(s.register_recruit("Marlow").ok,"actual registration "+starter[1])
  look(s,"story-punchclock");look(s,"story-quality-misdirected-mail")
  door(s,"orientation");ck(s.complete_elevator(),"elevator")
  look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"orientation grounding")
  look(s,"story-notice");look(s,"briefing");ck(s.resolve_orientation_debrief("witness").ok,"June search filed")
  door(s,"lab");ck(s.complete_lab_intro(),"lab intro")
  look(s,starter[0]);ck(s.choose(starter[1]),"chosen "+starter[1])
  app.state=s;app.load_map();await process_frame
  var found=0;var labels=0
  for n in app.world.get_node("Objects").find_children("*","Sprite2D",true,false):
   if not n.has_meta("specimen"):continue
   found+=1
   ck(n.visible==(n.get_meta("specimen")!=starter[1]),"pod visibility "+str(n.get_meta("specimen"))+" after "+starter[1])
  for n in app.world.get_node("FloorDetails").find_children("*","Label",true,false):
   if not n.has_meta("specimen_status"):continue
   labels+=1
   ck((n.text=="RELEASED")== (n.get_meta("specimen_status")==starter[1]),"pod status "+str(n.get_meta("specimen_status")))
  ck(found==3 and labels==3,"all three physical chambers")
 # Simulate a previously legitimate save on one of the newly staffed cells.
 var s=State.new()
 ck(s.load_case(OS.get_environment("ROOT")+"/materialis/fixtures/reception.json"),"earlier valid reception save")
 s.g.x=2;s.g.y=8
 ck(s.save_case("user://legacy-at-staff.json"),"legacy position may be saved intact")
 var old=State.new();ck(old.load_case("user://legacy-at-staff.json") and old.position()==Vector2i(2,8),"old save restores exact tile")
 app.state=old;app.load_map();await process_frame
 ck(not app.world.get_node("Objects/Point_personnel-staff-one").visible,"no overlap with restored recruit")
 ck(old.step(0,-1),"recruit can step safely away")
 app.refresh_field_objects();ck(app.world.get_node("Objects/Point_personnel-staff-one").visible,"staff returns after leaving")
 app.queue_free();await process_frame
 print("POD AND RESTORATION PASS ",checks);quit(0)
