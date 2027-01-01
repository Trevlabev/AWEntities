extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;printerr("FAIL ",m)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var route=s.route(Vector2i(d.x,d.y))
  if route.is_empty():return false
  for t in route.steps:
   if not s.step(t.x,t.y):return false
  return s.g.map==target
 return false
func work(s,id:String,a:String)->bool:
 if not go(s,id):ck(false,"reach "+id+" in "+s.g.map);return false
 var q=s.ordinary_hours_action(id,a,"user://193-maren-earned.json");ck(q.get("ok",false),"native Ordinary Hours "+id+" / "+a);return q.get("ok",false)
func topics(s,id:String)->Array:
 return s.personhood_topics(id).map(func(x):return x.id)
func finish():print("AFTERMATH CONTINUITY ",checks," checks / ",failures," failures");quit(1 if failures else 0)
func run():
 var S=load("res://scripts/State.gd")
 var s=S.new();var baseline=OS.get_environment("AWE_AFTER_BASELINE")=="1"
 ck(s.load_case("user://188-relay.json"),"load genuine prior Relay obligation save")
 ck(s.g.deadAirChapter.relay.delivered and s.g.alderBasin.phase=="closed" and s.g.ordinaryHours.phase=="idle","legacy save has actual later outcomes but no Ordinary Hours credit")
 ck(not s.g.observations.has("ordinary-maren-returned"),"do not fabricate earlier return")
 if not work(s,"ordinary-start","start"):finish();return
 if not work(s,"ordinary-plan","inspect") or not work(s,"ordinary-plan","geometry"):finish();return
 ck(door(s,"lab") and door(s,"orientation"),"native transit to training sector")
 if not work(s,"ordinary-access","inspect") or not work(s,"ordinary-access","acceptance"):finish();return
 ck(door(s,"reception"),"native reception route")
 if not work(s,"ordinary-transfer","inspect") or not work(s,"ordinary-transfer","authorization"):finish();return
 ck(not s.point_available("ordinary-employee"),"employee not projected in reception before control")
 ck(door(s,"orientation") and door(s,"lab"),"return to Vale through actual doors")
 if not work(s,"ordinary-lab","control"):finish();return
 ck(door(s,"orientation"),"reach controlled test")
 if not work(s,"ordinary-employee","consent") or not work(s,"ordinary-marker","marker") or not work(s,"ordinary-panel","test"):finish();return
 ck(topics(s,"ordinary-employee").is_empty(),"mandatory badge test not replaced by optional followup")
 if not work(s,"ordinary-employee","separate_badge") or not work(s,"ordinary-manifestation","observe") or not work(s,"ordinary-manifestation","separate"):finish();return
 ck(door(s,"reception"),"actual reception return after controlling the manifestation")
 ck(s.field_points().any(func(p):return p.id=="ordinary-employee" and p.x==11 and p.y==5),"Maren physically at original reception handover")
 if not work(s,"ordinary-personnel","close"):finish();return
 ck(s.g.ordinaryHours.phase=="closed" and not s.point_available("ordinary-employee"),"Maren leaves on paid time; no same-frame appearance")
 ck(not s.g.observations.has("ordinary-maren-returned"),"filing alone never creates a return receipt")
 ck(door(s,"orientation") and door(s,"reception"),"enter reception on later actual visit")
 ck(s.point_available("ordinary-employee") and s.g.observations.has("ordinary-maren-returned"),"Maren returns to new terminal only after actual later visit")
 if baseline:finish();return
 var points=s.field_points().filter(func(p):return p.id=="ordinary-employee")
 ck(points.size()==1 and points[0].get("workstation",false) and points[0].y in [4,5] and points[0].x in [14,15,16],"one actual workstation contact near authored terminal bank")
 if points.is_empty() or not go(s,"ordinary-employee"):ck(false,"Maren's workstation reachable");finish();return
 ck(s.nearby("ordinary-employee"),"Maren's workstation reachable")
 ck(topics(s,"ordinary-employee")==["aftermath_maren_desk","aftermath_maren_notice"],"both real history-dependent optional topics")
 ck(s.ordinary_hours_offer("ordinary-employee").kind=="dialogue","ordinary case cannot accidentally reopen")
 ck(s.save_case("user://193-maren-earned.json"),"earned post-return save")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true;app.state=s;app.start_case();app.cancel_cast_intro();await process_frame
 var actor=app.world.get_node_or_null("Objects/Point_ordinary-employee")
 ck(actor!=null and actor.get_meta("maren_workstation",false),"actual new Maren sprite projected at the work terminal")
 if actor!=null:
  var prior_sprite=app.player.position;var prior_world_time=app.world_time;var prior_state=s.g.duplicate(true);var anchor=actor.position
  app.reduced_scene_motion=false;app.player.position=actor.position+Vector2(120,0);app.world_time=.08;app.tick_maren_workstation();var pose_a=str(actor.get_meta("maren_work_frame",""));var tex_a=actor.texture
  app.world_time=.37;app.tick_maren_workstation();var pose_b=str(actor.get_meta("maren_work_frame",""))
  ck(pose_a.begins_with("up:interact:") and pose_b.begins_with("up:interact:") and pose_a!=pose_b and actor.texture!=tex_a and actor.position==anchor,"real authored workstation gesture, stable physical anchor")
  app.reduced_scene_motion=true;app.tick_maren_workstation();ck(str(actor.get_meta("maren_work_frame","")).begins_with("up:idle:"),"reduced-motion uses stationary idle frame")
  app.player.position=prior_sprite;app.world_time=prior_world_time;app.tick_maren_workstation();ck(s.g==prior_state,"workplace performance never mutates case state")
 app.interact_world("ordinary-employee");await process_frame
 ck(app.layer!=null and app.layer.name=="PersonhoodTopics","actual field interaction opens native conversation topics")
 ck(app.personhood_contact_name("ordinary-employee")=="MAREN ELLIS","canonical contact name in actual panel")
 var target=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="YOUR NEW DESK")
 ck(target.size()==1,"visible optional conversation button")
 if target.size()==1:
  var prior=s.g.duplicate(true);target[0].pressed.emit();await process_frame
  ck(app.layer.name=="BureauSpeakerDialogue","actual conversation pages presented")
  for i in range(5):
   if s.g.personhood.seen.has("aftermath_maren_desk"):break
   app.advance_page();await process_frame
  ck(s.g.personhood.seen.has("aftermath_maren_desk") and not topics(s,"ordinary-employee").has("aftermath_maren_desk"),"completed topic recorded once; no stale repeat")
  ck(s.g.credits==prior.credits and s.g.ordinaryHours==prior.ordinaryHours and s.g.alderBasin==prior.alderBasin and s.g.deadAirChapter==prior.deadAirChapter and s.g.party==prior.party,"optional conversation did not mutate campaign or party")
 app.show_journal("observations");await process_frame
 ck(app.layer.find_child("Observation_ordinary-maren-returned",true,false)!=null,"new return record has canonical dossier artwork and renders in actual Observations tab")
 ck(app.layer.find_child("Observation_alder_trail_commit",true,false)!=null and app.layer.find_child("Observation_memetic_commit_interior",true,false)!=null,"actual previously artless Alder and Memetic records no longer truncate the entire archive")
 var row_count=0
 for id in s.g.observations:
  if app.layer.find_child(("Observation_"+str(id)).validate_node_name(),true,false)!=null:row_count+=1
 ck(row_count==s.g.observations.size(),"every earned observation row renders; missing art never hides prose")
 app.close_panel();await process_frame
 var reloaded=S.new();ck(reloaded.load_case(),"actual topic saves through native UI")
 ck(reloaded.g.observations.has("ordinary-maren-returned") and reloaded.g.personhood.seen.has("aftermath_maren_desk"),"arrival and completed conversation survive reload")
 if reloaded.g.observations.has("ordinary-maren-returned"):
  ck(reloaded.field_points().filter(func(p):return p.id=="ordinary-employee").size()==1,"reload does not duplicate Maren or replay case")
 # The two staff members' actual job follows the committed chapter state.
 ck(s.DirectorateStaff.duty(s,"personnel-staff-one")[0]=="INDEPENDENT DATE","personnel work updated after real warning")
 ck(go(s,"personnel-staff-one"),"reach actual personnel employee")
 var staff=s.DirectorateStaff.dialogue(s,s.personhood_definition,"personnel-staff-one")
 ck(not staff.get("pages",[]).is_empty() and str(staff.pages[0].text).contains("Maren"),"staff discuss actual returned coworker rather than stale June intake")
 # Independent native route for late revisits; no fabricated quest completion.
 ck(door(s,"orientation") and door(s,"lab") and door(s,"operations"),"return to Field Operations")
 ck(go(s,"alder-assignment") and s.alder_action("alder-assignment","depart","user://193-field-aftermath.json").get("ok",false),"revisit closed Alder Basin through established assignment")
 if s.g.map=="alder_square":ck(door(s,"alder_town"),"visit neighborhood")
 ck(go(s,"alder-resident") and topics(s,"alder-resident").has("aftermath_elsie_home"),"Elsie has a new personal follow-up only after the case")
 ck(go(s,"alder-theo") and topics(s,"alder-theo").has("aftermath_theo_monitor"),"Theo has optional county follow-up")
 ck(door(s,"operations"),"return from inhabited Alder road")
 ck(go(s,"chapter2-assignment") and s.chapter2_action("chapter2-assignment","depart","user://193-field-aftermath.json").get("ok",false),"revisit completed Broadcast Ridge without replaying opening")
 ck(go(s,"chapter2-compare") and topics(s,"chapter2-compare")==["aftermath_lena_original","aftermath_lena_warning"],"Lena's actual field contact carries both independent warning conversations")
 if s.nearby("chapter2-compare"):
  var row=s.personhood_topics("chapter2-compare").filter(func(t):return t.id=="aftermath_lena_warning")
  ck(row.size()==1 and s.personhood_complete("chapter2-compare",row[0].id,row[0].token,"user://193-lena-followup.json"),"Lena's delivered-warning discussion records once")
  ck(not topics(s,"chapter2-compare").has("aftermath_lena_warning"),"Lena's completed scene no longer offered")
  var after=S.new();ck(after.load_case("user://193-lena-followup.json") and after.g.personhood.seen.has("aftermath_lena_warning"),"Lena follow-up survives native reload")
 ck(door(s,"broadcast_station"),"revisit station via existing door")
 ck(go(s,"chapter2-custody") and topics(s,"chapter2-custody").is_empty(),"custody terminal does not impersonate physically absent Lena")
 # Check more general statewide NPC fallbacks without changing any state.
 var mentor=s.DirectorateContinuity.context(s,"training")
 ck(not mentor.get("pages",[]).is_empty() and str(mentor.pages[0].text).contains("conditional warning"),"Vale fallback reflects later completed warning")
 var rhea=s.DirectorateContinuity.context(s,"rhea-closing")
 ck(not rhea.get("pages",[]).is_empty() and str(rhea.pages[0].text).contains("lower houses"),"Rhea fallback reflects community's actual independent warning")
 app.queue_free();await process_frame
 finish()
