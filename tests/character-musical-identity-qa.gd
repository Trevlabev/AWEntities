extends SceneTree
const Policy=preload("res://scripts/MusicPolicy.gd")
const Interference=preload("res://scripts/Interference.gd")
var passed=0
var failed=0
func ck(ok:bool,msg:String):
 if ok:passed+=1;print("PASS ",msg)
 else:failed+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func exact(app,key:String)->bool:
 var s=load("res://assets/music/"+key+".ogg") as AudioStreamOggVorbis
 return app.music_key==key and app.music.stream is AudioStreamOggVorbis and app.music.stream.packet_sequence==s.packet_sequence and app.music.playing
func near(state,id:String)->bool:
 for p in state.field_points():
  if p.id!=id:continue
  var route=state.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for step in route.steps:
   if not state.step(step.x,step.y):return false
  return state.nearby(id)
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.audio_suspended=false;app.reduced_scene_motion=true
 for k in ["leitmotif_vale","leitmotif_mercer","leitmotif_rhea","leitmotif_june","leitmotif_rao","rv_master_clock","rv_truths","rv_emergency"]:
  ck(app.available_music.has(k),"asset imported into native manager "+k)
 ck(app.state.load_case("user://fabula-optional-lab.json"),"earned lab fixture")
 app.start_case();await process_frame
 ck(near(app.state,"training"),"walk to actual Vale training point")
 var offers=app.state.personhood_topics("training")
 print("Vale offers: ",offers.map(func(o):return o.id))
 var matched=offers.filter(func(o):return o.id=="vale_base_motif")
 ck(not matched.is_empty(),"actual partner-specific Vale dialogue offered")
 if not matched.is_empty():
  app.show_pages(matched[0].pages,app.close_panel);await process_frame
  ck(exact(app,"leitmotif_vale"),"actual partner dialogue plays Vale's preferred recording")
  app.close_panel();await create_timer(1.2).timeout
  ck(app.music_key=="hq" and not app.spare_music.playing,"regional cue restored without orphan")
 var lesson=app.state.interact("training")
 if lesson.get("pages",[]).size()>0:
  app.handle(lesson);await process_frame
  ck(exact(app,"rv_hypothesis"),"actual mandatory training dialogue uses full preferred Vale cue")
  app.close_panel();await process_frame
 ck(app.state.load_case("user://episode-zero-post.json"),"earned finale fixture")
 app.start_case();await process_frame
 ck(near(app.state,"deploy"),"walk to actual Mercer deployment point")
 print("Mercer offers: ",app.state.personhood_topics("deploy").map(func(o):return o.id))
 var mercer=app.state.personhood_topics("deploy").filter(func(o):return o.id=="officer_certified")
 if mercer.is_empty():mercer=app.state.personhood_topics("deploy").filter(func(o):return o.id=="officer_reunited")
 ck(not mercer.is_empty(),"Mercer personalized dialogue actually available")
 if not mercer.is_empty():
  app.show_pages(mercer[0].pages,app.close_panel);await process_frame
  ck(exact(app,"leitmotif_mercer"),"Mercer dialogue plays Bring Them Home reprise")
  app.close_panel();await process_frame
 app.request_narrative_music("vestigia_vale");await process_frame
 app.request_character_reprise("leitmotif_mercer");ck(exact(app,"vestigia_vale"),"existing authored cue cannot be stolen")
 app.clear_music_context();app.scored_story_film=true
 var before=app.music_key;app.request_character_reprise("rv_hypothesis")
 ck(app.music_key==before,"scored cinematic retains audio ownership")
 app.scored_story_film=false
 app.play_one_shot("victory");app.request_character_reprise("leitmotif_vale")
 ck(app.music_key=="victory","reprise cannot steal a one-shot")
 app.music_one_shot="";app.refresh_music()
 app.state.begin_battle("AWE-010","wild","Standard Environment",false);app.refresh_music()
 before=app.music_key;app.request_character_reprise("leitmotif_mercer")
 ck(app.music_key==before,"battle keeps authority")
 app.state.g.battle=null;app.close_panel()
 for k in ["rv_master_clock","rv_truths","rv_emergency"]:
  app.request_narrative_music(k);await process_frame
  ck(exact(app,k) and not app.music.stream.loop,"new original recording is actual finite incident cue "+k)
  app.clear_music_context()
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("CHARACTER MUSIC ",passed," passed / ",failed," failed")
 quit(int(failed>0))
