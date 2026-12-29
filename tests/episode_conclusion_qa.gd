extends SceneTree
const State=preload("res://scripts/State.gd")
const Finale=preload("res://scripts/EpisodeConclusion.gd")
var checks=0
func _initialize():call_deferred("run")
func ck(v,msg):
 checks+=1
 if not v:push_error(msg);quit(1);assert(v,msg)
 print("PASS ",msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func look(s,id:String)->Dictionary:
 return s.interact(id) if go(s,id) else {}
func run():
 var rootpath=OS.get_environment("ROOT")
 var fixtures=rootpath+"/next-quality/directorate-life/journey-r2-xdg/data/godot/app_userdata/AWEntities- IRREGULAR/"
 var out=OS.get_environment("OUT")
 var s=State.new()
 ck(not Finale.ready(s) and Finale.record(s).is_empty() and Finale.pages(s).is_empty(),"no fresh save spoilers")
 ck(s.load_case(fixtures+"return-dark-exit.json"),"actual platform pre-exit fixture")
 ck(not Finale.ready(s),"no premature conclusion after speaker resolution")
 ck(s.leave_dark_with_june().ok,"actual June exit")
 ck(not Finale.ready(s),"no conclusion before reunion")
 look(s,"return-june");ck(s.flag("darkReunited"),"actual reunion")
 ck(not Finale.ready(s),"no conclusion before debrief")
 look(s,"rhea-closing");ck(s.acknowledge_liminal("debrief"),"actual debrief")
 ck(not Finale.ready(s),"no conclusion before future entry read")
 ck(go(s,"story-caseboard"),"actual movement to field board")
 ck(s.save_case(out+"/before-conclusion.json"),"earned fixture before conclusion")
 var before=s.g.duplicate(true)
 var event=s.interact("story-caseboard")
 ck(event.kind=="episodeConclusion" and s.g.returnSpine.future,"only existing future entry commits")
 var normalized=s.g.duplicate(true);normalized.returnSpine.future=false
 ck(normalized==before,"no gameplay changes beyond existing flag")
 ck(Finale.ready(s) and Finale.record(s).subject==s.g.name and Finale.record(s).date=="TOMORROW","actual personal record and canonical date")
 ck(event.pages.size()==4 and event.pages[2].speaker=="JUNE","existing human resolution preserved")
 var stable=s.g.duplicate(true)
 ck(Finale.pages(s)==event.pages and s.g==stable,"read-only reproducible scene")
 ck(s.save_case(out+"/after-conclusion.json"),"post-event state saved")
 ck(s.load_case(out+"/after-conclusion.json") and Finale.ready(s),"restore earned final record")
 var repeat=s.interact("story-caseboard")
 ck(repeat.get("episode_review",false),"actual caseboard exposes replay without a second future event")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case();ck(app.state.load_case(out+"/before-conclusion.json"),"actual application fixture")
 app.load_map();await process_frame
 var slip=app.world.get_node_or_null("Objects/EpisodeReturnSlip")
 ck(is_instance_valid(slip) and slip.visible,"actual prop printed after debrief")
 ck(not Finale.ready(app.state),"prop doesn't itself disclose/commit future entry")
 app.interact_world("story-caseboard");await process_frame
 ck(Finale.ready(app.state),"actual UI commits via native state")
 ck(app.layer.name=="EpisodeReturnRecord","physical record inspection rendered")
 ck(app.layer.find_child("ReturnSubject",true,false).text==app.state.g.name.to_upper(),"display name dynamic")
 ck(app.layer.find_child("ReturnDate",true,false).text=="TOMORROW","actual displayed date")
 var committed=app.state.g.duplicate(true)
 app.show_episode_pages();await process_frame
 ck(app.layer.name=="BureauSpeakerDialogue","actual portrait-based cinematic")
 ck(app.page_queue.size()==3,"authored scene delivered once")
 app.skip_humanity_scene("EPISODE_ZERO_CONCLUSION");await process_frame
 ck(app.layer.name=="EpisodeZeroConclusion" and app.layer.find_child("ContinueAfterEpisode",true,false)!=null,"skip reaches complete ending")
 ck(app.state.g==committed,"skip cannot change canonical state")
 app.close_panel();await process_frame
 ck(not app.modal and Finale.ready(app.state) and app.state.g==committed,"continue exploration without duplicate facts")
 app.show_journal();await process_frame
 ck(app.layer.find_child("ReviewEpisodeConclusion",true,false)!=null,"journal replay")
 app.begin_episode_conclusion();await process_frame
 ck(app.layer.name=="EpisodeReturnRecord" and app.state.g==committed,"replay has no state mutation")
 app.close_panel();await process_frame
 ck(not app.modal and app.state.g==committed,"interrupt replay returns to field")
 app.reduced_scene_motion=true;app.begin_episode_conclusion();await process_frame
 ck(app.layer.find_child("PhysicalReturnRecord",true,false).modulate.a==1.0,"reduced motion static ready")
 app.show_episode_summary();await process_frame;app.finish_episode_title();await process_frame
 ck(not app.running and app.title_layer.name=="TitleScreen","save & return to title")
 var saved=State.new();ck(saved.load_case(State.SAVE_PATH) and Finale.ready(saved) and saved.g.returnSpine.future,"completed save survives title return")
 app.queue_free();await process_frame
 print("CONCLUSION PASS ",checks);quit(0)
