extends SceneTree
const State=preload("res://scripts/State.gd")
const Staff=preload("res://scripts/DirectorateStaff.gd")
const Appearance=preload("res://scripts/RecruitAppearance.gd")
var checks=0
func _initialize():call_deferred("run")
func ck(v,msg):
 checks+=1
 if not v:push_error(msg);quit(1);assert(v,msg)
 print("PASS ",msg)
func near(s:State,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func point_checks(s:State,n:int):
 var points=Staff.points(s)
 ck(points.size()==n,"staff count "+str(s.g.map))
 var used={}
 for p in points:
  var cell=Vector2i(p.x,p.y)
  ck(not used.has(cell) and s.valid_cell(cell,s.map_data()) and s.door_at(cell).is_empty(),"valid unique staff point "+p.id)
  used[cell]=true
  ck(s.point_available(p.id) and s.point_at(cell).id==p.id,"native point authority "+p.id)
  ck(Appearance.valid(Staff.profile(p.id)),"valid profile "+p.id)
  ck(Staff.look(p.id,"down")!=null and Appearance.portrait_texture(Staff.profile(p.id))!=null,"matched native sprite & portrait "+p.id)
func exchange(s:State,id:String,expected:String,authored=true):
 ck(near(s,id),"actual walk to "+id)
 var before=s.g.duplicate(true);var result=s.interact(id)
 ck(result.get("kind","")=="dialogue" and not result.get("pages",[]).is_empty(),"native optional exchange "+id)
 ck(s.g==before,"no false gameplay state "+id)
 ck(result.pages.any(func(p):return p.text.contains(expected)),"contextually correct text "+id)
 if authored:ck(result.pages.all(func(p):return Staff.is_staff(p.role) and not Appearance.portrait_texture(Staff.profile(p.role))==null),"all speakers visibly grounded "+id)
func run():
 var home=OS.get_environment("ROOT")
 var out=OS.get_environment("OUT")
 var s=State.new()
 point_checks(s,2)
 exchange(s,"personnel-staff-one","personnel desk",false)
 ck(not s.point_available("research-staff-one"),"other map staff unavailable")
 ck(s.load_case(home+"/materialis/fixtures/reception.json"),"0.61 reception save loads")
 point_checks(s,2)
 exchange(s,"personnel-staff-two","next Thursday")
 ck(s.personhood_topics("register").all(func(p):return p.role!="ambient"),"same exchange no longer offscreen in existing dialogue")
 ck(s.save_case(out+"/staff-reception.json"),"earned reception fixture for visual QA")
 ck(s.load_case(home+"/humanity3/fixtures/vale.json"),"0.63 predeployment lab save loads")
 point_checks(s,4)
 exchange(s,"research-staff-one","statistically significant")
 exchange(s,"maintenance-staff-two","trying to establish")
 ck(s.save_case(out+"/staff-lab.json"),"earned lab fixture for visual QA")
 ck(s.load_case(home+"/humanity3/fixtures/mercer.json"),"0.63 completed save loads")
 point_checks(s,2)
 exchange(s,"operations-staff-one","June's back")
 ck(s.save_case(out+"/staff-operations.json"),"earned post-debrief fixture for visual QA")
 ck(s.load_case(out+"/staff-operations.json"),"staff state save/reload unchanged")
 exchange(s,"operations-staff-two","welcome home")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case()
 ck(app.state.load_case(out+"/staff-lab.json"),"UI loads lab fixture")
 app.load_map();await process_frame
 var obj=app.world.get_node("Objects")
 for i in range(3):
  var bank=obj.get_node("Obstacle_"+str(i))
  var expected=["lab-memetic-terminal","lab-patterned-terminal","lab-astral-terminal"][i]
  ck(bank.texture.resource_path.ends_with(expected+".png"),"actual station art "+expected)
  ck(bank.texture.get_size().y*bank.scale.y<=37.41,"common station envelope "+expected)
  ck(bank.position==Vector2(96+120*i,96),"station anchors preserved "+expected)
 for p in Staff.points(app.state):
  var actor=obj.get_node_or_null("Point_"+p.id) as Sprite2D
  ck(actor!=null and actor.visible and actor.texture!=null and actor.material!=null,"actual grounded lab NPC "+p.id)
 var point="maintenance-staff-two";app.interact_world(point);await process_frame
 ck(is_instance_valid(app.layer) and str(app.layer.name)=="BureauSpeakerDialogue","actual direct staff speaker panel")
 ck(app.layer.find_child("ConversationPortrait",true,false).material!=null,"matching portrait palette in speaker UI")
 ck(app.layer.find_child("SpeakerSprite",true,false).material!=null,"matching sprite palette in speaker UI")
 app.close_panel();await process_frame
 ck(not app.modal,"staff dialogue cancel returns field")
 app.reduced_scene_motion=true;Staff.animate(obj,app.state,42.0,true)
 for p in Staff.points(app.state):
  var a=obj.get_node("Point_"+p.id)
  ck(a.get_meta("staff_look","")==("right" if p.id.ends_with("-one") else "left"),"reduced motion stable "+p.id)
 app.queue_free();await process_frame
 print("DIRECTORATE PASS ",checks);quit(0)
