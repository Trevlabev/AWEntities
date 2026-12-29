extends SceneTree
const State=preload("res://scripts/State.gd")
const Personhood=preload("res://scripts/Personhood.gd")
var checks=0
func _initialize():call_deferred("run")
func ck(v,msg):
 checks+=1
 if not v:push_error(msg);quit(1);assert(v,msg)
 print("PASS ",msg)
func near(s:State,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var q=s.route(Vector2i(p.x,p.y))
  if q.is_empty():return false
  for d in q.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func offer(s:State,point:String,id:String)->Dictionary:
 for row in s.personhood_topics(point):
  if row.id==id:return row
 return {}
func only_history(old:Dictionary,new:Dictionary)->bool:
 var a=old.duplicate(true);var b=new.duplicate(true);a.erase("personhood");b.erase("personhood")
 return a==b
func run():
 var oldroot=OS.get_environment("FIXTURES")
 var out=OS.get_environment("OUT")
 var s=State.new()
 ck(s.g.personhood==Personhood.fresh(),"new case presentation history initialized")
 ck(s.personhood_topics("register").is_empty(),"registration cannot be intercepted by optional conversation")
 ck(s.load_case(oldroot+"/chapter-before-rhea.json"),"0.61 former save migrates")
 ck(s.g.personhood==Personhood.fresh(),"legacy missing history defaults empty")
 ck(near(s,"training"),"actual movement to Vale")
 var rows=s.personhood_topics("training")
 ck(not offer(s,"training","vale_base_motif").is_empty(),"starter-specific Motif conversation")
 ck(offer(s,"training","vale_base_whisplet").is_empty() and offer(s,"training","vale_base_facet").is_empty(),"no wrong-family lines")
 ck(not offer(s,"training","vale_orientation_predeploy").is_empty(),"predeployment Vale topic")
 ck(s.personhood_topics("rival").is_empty(),"mandatory Rhea training battle takes priority")
 var before=s.g.duplicate(true);var topic=offer(s,"training","vale_base_motif")
 ck(s.personhood_topics("training")==rows and before==s.g,"offer query never writes state")
 ck(not s.personhood_complete("training",topic.id,"forged","user://personhood-test.json"),"forged token rejected")
 ck(s.save_case(out+"/vale.json"),"actual Vale navigation fixture saved")
 ck(s.personhood_complete("training",topic.id,topic.token,"user://personhood-test.json"),"seen completion saves through native State")
 ck(only_history(before,s.g),"only presentation history changed, no gameplay data")
 ck(offer(s,"training",topic.id).is_empty(),"one-shot correctly suppressed")
 var restored=State.new();ck(restored.load_case("user://personhood-test.json"),"exact new save reload")
 ck(offer(restored,"training",topic.id).is_empty(),"seen survives save reload")
 var g1=restored.personhood_topics("training").filter(func(x):return x.policy=="greeting")[0]
 ck(restored.personhood_complete("training",g1.id,g1.token,"user://personhood-test.json"),"greeting completion increments")
 var g2=restored.personhood_topics("training").filter(func(x):return x.policy=="greeting")[0]
 ck(g1.id!=g2.id,"greetings rotate")
 # Actual lab returned fixture; joint scene earned by canonical action chain.
 ck(s.load_case(oldroot+"/return-heart-exit.json"),"earned Heart fixture loads")
 ck(s.return_from_heart().ok,"actual return to Compatibility Lab")
 ck(s.interact("return-switch").kind=="liminalAstralReturn","original switch briefing not intercepted")
 ck(s.acknowledge_liminal("astral_return"),"actual return briefing acknowledged")
 ck(s.return_switch_action("test").ok,"actual switch test")
 ck(near(s,"training"),"actual move to Vale after switch test")
 ck(not offer(s,"training","joint_a").is_empty(),"joint scene only after tested switch")
 ck(s.save_case(out+"/joint.json"),"actual joint fixture saved")
 # Genuine direct exposure blackout tracked; no phantom counter for existing old saves.
 ck(s.load_case(oldroot+"/return-switch-offer.json"),"actual socketed fixture loads")
 ck(s.start_direct_exposure("lab:return-switch").ok,"actual ritual begins")
 var result={}
 for i in range(12):
  result=s.direct_exposure_action("seal")
  if result.get("status")=="blackout":break
 ck(result.get("status")=="blackout" and int(s.g.personhood.blackouts)==1,"actual blackout advances history exactly once")
 ck(not s.direct_exposure_active(),"blackout cleared canonical ritual")
 ck(s.save_case("user://personhood-blackout.json"),"blackout history persists")
 ck(s.load_case(oldroot+"/right-of-return-full.json"),"old completed campaign remains loadable")
 ck(near(s,"deploy"),"actual walk to Mercer after debrief")
 ck(s.personhood_topics("deploy").any(func(x):return x.id=="officer_certified"),"Mercer acknowledges actual certification")
 ck(s.personhood_topics("deploy").any(func(x):return x.id=="joint_b"),"joint reunion scene after debrief")
 ck(not s.personhood_topics("deploy").any(func(x):return x.id=="officer_blackout"),"no invented blackout in old campaign save")
 ck(s.save_case(out+"/mercer.json"),"after-debrief Mercer visual fixture")
 # Native rendered UI: direct menu, interruption, portrait/scene completion and persistence.
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case();ck(app.state.load_case(out+"/vale.json"),"UI loads earned Vale fixture")
 app.load_map();await process_frame
 app.interact_world("training");await process_frame
 ck(is_instance_valid(app.layer) and str(app.layer.name)=="PersonhoodTopics","direct conversation menu opens")
 ck(app.layer.find_children("*","Button",true,false).any(func(b):return b.text=="MOTIF"),"actual starter topic button")
 var q=offer(app.state,"training","vale_base_motif");app.play_personhood_topic("training",q.id,q.token);await process_frame
 ck(app.state.g.personhood.seen.is_empty(),"opening dialogue does not mark seen")
 app.close_panel();await process_frame
 ck(not offer(app.state,"training",q.id).is_empty(),"cancel remains repeatable")
 app.interact_world("training");app.play_personhood_topic("training",q.id,q.token);await process_frame
 app.advance_conversation();app.advance_conversation();await process_frame
 ck(q.token in app.state.g.personhood.seen,"complete actual page marks seen")
 ck(is_instance_valid(app.layer) and str(app.layer.name)=="PersonhoodTopics","returns directly to character topics")
 app.close_panel()
 ck(app.state.load_case(out+"/joint.json"),"UI loads joint fixture")
 app.load_map();await process_frame;app.interact_world("training")
 var joint=offer(app.state,"training","joint_a");app.play_personhood_topic("training",joint.id,joint.token);await process_frame
 ck(is_instance_valid(app.world.get_node_or_null("Objects/PersonhoodGuest")),"actual scene shows visiting officer")
 ck(joint.token not in app.state.g.personhood.seen,"joint opening not considered finished")
 app.close_panel();await process_frame
 ck(app.world.get_node_or_null("Objects/PersonhoodGuest")==null,"interrupt removes temporary character")
 ck(not offer(app.state,"training",joint.id).is_empty(),"joint sequence available after interruption")
 app.queue_free();await process_frame
 print("PERSONHOOD CHECKS ",checks);quit()
