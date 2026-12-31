extends SceneTree
const S=preload("res://scripts/State.gd")
const Policy=preload("res://scripts/MusicPolicy.gd")
var checks=0;var failures=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true;app.audio_suspended=false
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var s=S.new();s.visit("lab");s.g.x=10;s.g.y=5
  ck(s.choose(starter),"native partner choice "+starter)
  var a=S.TrainerCircuit.assignment(s.g,s.data)
  ck(a.player==starter and a.vale!=a.rhea and a.vale!=starter and a.rhea!=starter,"three independently assigned canon partners")
  for role in ["vale","rhea"]:
   var row=S.TrainerCircuit.claim_plan(s,role)
   ck(not row.is_empty() and row.species==a[role],"actual "+role+" reaches assigned pod")
   if row.is_empty():continue
   var origin:Vector2i=row.origin
   for cell in row.path:
    ck(s.valid_cell(cell,s.map_data()) and abs(cell.x-origin.x)+abs(cell.y-origin.y)==1,"foot-planted route valid")
    origin=cell
   ck(abs(origin.x-row.pod.x)+abs(origin.y-row.pod.y)==1 and row.back[-1]==row.origin,"adjacent physical pod and real return path")
  ck(s.save_case("user://150-assigned-"+starter+".json"),"save with actual assignments")
  var re=S.new();ck(re.load_case("user://150-assigned-"+starter+".json") and re.g.valePartner==a.vale,"restore without second claim state")
  app.state=re;app.start_case();await process_frame
  var objects=app.world.get_node("Objects")
  for role in ["vale","rhea"]:
   var companion=objects.get_node_or_null("ColleaguePartner_"+role)
   ck(companion!=null and companion.visible and companion.get_meta("CreatureArtId","")==a[role],"actual canonical "+role+" companion shown on reload")
  for node in objects.find_children("*","Sprite2D",true,false):
   if node.has_meta("specimen"):ck(not node.visible,"all three claimed compatibility pods physically empty")
  var where=Vector2i(10,9);var route=re.route(where);for d in route.steps:re.step(d.x,d.y)
  var lesson=re.interact("training")
  ck(lesson.kind=="battle" and re.g.battle.enemy.id==a.vale and lesson.pages[0].text.contains(re.data.entities[a.vale].name),"Vale introduces the actual matching partner")
  ck(re.g.battle.trainer and re.training_details().stage==0,"prior tutorial mechanic retained")
  ck(Policy.resolve(true,"lab",{},true,re.g.battle,lesson.music_cue,true)=="rv_hypothesis","conversational prelude uses actual Vale leitmotif")
  ck(Policy.resolve(true,"lab",{},true,re.g.battle)=="vale_calculus","tutorial uses specific Vale battle theme")
  ck(re.save_case("user://150-lesson-"+starter+".json"),"active Vale tutorial battle persists")
  app.state=re;app.handle(lesson);await process_frame
  ck(app.music_key=="rv_hypothesis" and app.page_queue.size()>0,"actual displayed pre-battle dialogue")
  app.show_battle();await process_frame
  ck(app.music_key=="vale_calculus" and app.music.stream is AudioStreamOggVorbis and app.music.stream.loop,"actual native Vale track playing and looped")
  ck(app.music_loop_start==.5 and is_equal_approx(app.music_loop_end,178.65),"verified loop bounds applied")
  re.g.battle=null;app.close_panel()
 for row in S.TrainerCircuit.TRIALS:
  var b={"kind":"rival_rematch","trainer_trial":row.id,"trainer":true,"enemy":{"id":"AWE-001"}}
  ck(Policy.resolve(true,"lab" if row.role=="vale" else "operations",{},true,b)==("vale_calculus" if row.role=="vale" else "agent"),"correct cue for "+row.id)
 var legacy=S.new();legacy.choose("AWE-004");legacy.visit("lab");legacy.g.x=10;legacy.g.y=8;legacy.begin_battle("AWE-010","training","Harmonic Chamber",true);legacy.g.battle.calibration_step=0
 ck(legacy.save_case("user://150-legacy-active-training.json"),"historical Scribbit active calibration allowed")
 ck(S.new().load_case("user://150-legacy-active-training.json"),"old active lesson restores safely")
 for au in app.find_children("*","AudioStreamPlayer",true,false):au.stop()
 app.queue_free();await process_frame;print("COLLEAGUE BINDINGS ",checks-failures,"/",checks);quit(int(failures>0))
