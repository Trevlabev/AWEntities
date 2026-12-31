extends SceneTree
const S=preload("res://scripts/State.gd")
var passed=0
var failed=0
func ck(ok:bool,msg:String):
 if ok:passed+=1;print("PASS ",msg)
 else:failed+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func near(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.audio_suspended=false;app.reduced_scene_motion=true;app.state.new_case();app.state.set_ecology_enabled(false)
 app.start_case();await process_frame
 ck(near(app.state,"register") and app.state.register_recruit("Marlow").ok,"ordinary intake registration")
 ck(near(app.state,"rhea-reception"),"walk to actual early June witness")
 var r=app.state.interact("rhea-reception")
 ck(r.get("pages",[]).size()>0 and r.pages[0].get("leitmotif_cue","")=="leitmotif_june_absence","authored scene anchors original June recording")
 app.handle(r);await process_frame
 var source=load("res://assets/music/leitmotif_june_absence.ogg") as AudioStreamOggVorbis
 ck(app.available_music.has("leitmotif_june_absence") and app.music_key=="leitmotif_june_absence" and app.music.stream.packet_sequence==source.packet_sequence and app.music.playing,"exact new finite recording plays in the real scene")
 app.close_panel();await create_timer(1.3).timeout
 ck(app.music_key=="hq" and not app.spare_music.playing,"old regional score resumes; no competing player")
 var s=S.new()
 ck(s.load_case(OS.get_environment("EXACT")),"actual prior finale saved case")
 ck(near(s,"deploy"),"walk to Mercer")
 # No false welfare topic for a player who has not experienced a blackout.
 s.g.personhood.blackouts=0
 ck(s.personhood_topics("deploy").all(func(t):return t.id!="officer_blackout"),"new dialogue remains gated before exposure failure")
 s.g.personhood.blackouts=1
 var offers=s.personhood_topics("deploy").filter(func(t):return t.id=="officer_blackout")
 ck(offers.size()==1 and offers[0].pages.any(func(p):return "You came back. That matters more than a clean report." in p.text),"exact authored Mercer callback on failure gate")
 ck(door(s,"lab") and near(s,"training"),"walk to Vale")
 var topics=s.personhood_topics("training").filter(func(t):return t.id=="vestigia_vale_meridian")
 ck(topics.size()==1 and topics[0].pages.any(func(p):return "That is a useful result. Not a satisfying one" in p.text),"exact authored Vale response after witnessed disagreement")
 var resolved=S.new()
 ck(resolved.load_case("user://ordinary-hours-test.json") and resolved.g.ordinaryHours.phase=="closed","actual completed Ordinary Hours alternate journey")
 ck(door(resolved,"orientation") and door(resolved,"lab") and near(resolved,"ordinary-lab"),"walk to real Meridian contact after closure")
 var before=resolved.g.duplicate(true)
 var ordinary=resolved.ordinary_hours_action("ordinary-lab","rao","user://handoff-dialogue-qa.json")
 ck(ordinary.get("ok",false) and ordinary.get("pages",[]).any(func(p):return "A measurement is not consent." in p.text),"live Rao dialogue includes exact authored consent line")
 ck(resolved.g==before,"optional independent review does not mutate case or reward")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("CONVERGENCE HANDOFF DIALOGUE ",passed," passed / ",failed," failed")
 quit(int(failed>0))
