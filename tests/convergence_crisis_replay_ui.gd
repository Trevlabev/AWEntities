extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func snap(name:String):
 await process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("GALLERY_FIXTURE")) and s.g.map=="astral_gallery","real earned pre-alignment fixture")
 ck(s.astral_puzzle_action("gallery","convergent").ok,"native committed span")
 var point=s.field_points().filter(func(x):return x.id=="gallery-echo")[0]
 var path=s.route(Vector2i(point.x,point.y))
 for d in path.steps:s.step(d.x,d.y)
 ck(s.nearby("gallery-echo"),"walking actual committed route")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();app.reduced_scene_motion=false
 app.handle(s.interact("gallery-echo"));await process_frame
 ck(s.g.observations.has("gallery-echo") and app.layer.name=="CrisisWitness","authored retained image leads into cinematic")
 var before=s.g.duplicate(true)
 var seq=app.layer.get_node("CosmologicalCrisisSequence")
 ck(is_instance_valid(seq.retained_film) and seq.retained_film.is_playing(),"actual new retained-image film plays")
 await create_timer(2.5).timeout;await snap("01-retained-image")
 app.layer.get_node("CrisisContinue").pressed.emit();await process_frame
 ck(seq.finished and not seq.retained_film.visible and seq.result_note.modulate.a==1.0,"skip reveals observed evidence")
 ck(s.g==before,"no additional facts or mutation")
 await snap("02-retained-image-settled")
 app.close_panel();await process_frame
 ck(s.load_case(OS.get_environment("COMPLETE_FIXTURE")) and State.EpisodeConclusion.ready(s),"migrate existing complete record")
 app.start_case();app.reduced_scene_motion=false
 app.show_journal();await process_frame
 var review=app.layer.find_child("ReviewIndependentThreshold",true,false)
 ck(is_instance_valid(review),"existing saved case exposes footage replay in case file")
 before=s.g.duplicate(true)
 review.pressed.emit();await process_frame
 ck(app.layer.name=="CrisisWitness","existing save can replay actual cinematic")
 app.layer.get_node("CrisisContinue").pressed.emit();await process_frame
 ck(s.g==before,"review does not alter case")
 app.close_panel();await process_frame
 app.begin_episode_conclusion();await process_frame
 var film=app.layer.find_child("TemporalRecordFilm",true,false)
 ck(app.layer.name=="EpisodeReturnRecord" and is_instance_valid(film) and film.is_playing(),"new printer cinematic on actual epilogue")
 ck(app.layer.find_child("PhysicalReturnRecord",true,false).modulate.a==0,"record waits for witnessed physical printing")
 await create_timer(3.5).timeout;await snap("03-temporal-printer")
 app.layer.get_node("ReadEpisodeEntry").pressed.emit();await process_frame
 ck(not film.visible and app.layer.find_child("PhysicalReturnRecord",true,false).modulate.a==1,"skip printing to exact record")
 ck(app.layer.find_child("ReturnSubject",true,false).text==str(s.g.name).to_upper() and app.layer.find_child("ReturnDate",true,false).text=="TOMORROW","canonical selected name and future date, no trailer redaction")
 ck(s.g==before,"temporal presentation read-only")
 await snap("04-temporal-record")
 app.close_panel();await process_frame
 app.begin_episode_conclusion();await process_frame
 var natural=app.layer.find_child("TemporalRecordFilm",true,false)
 await create_timer(7.2).timeout;await process_frame
 ck(is_instance_valid(natural) and not natural.visible and app.layer.get_node("ReadEpisodeEntry").text=="READ RETURN ENTRY","natural playback settles without requiring skip")
 ck(s.g==before,"natural playback read-only")
 app.close_panel();await process_frame
 app.reduced_scene_motion=true;app.begin_episode_conclusion();await process_frame
 ck(app.layer.find_child("TemporalRecordFilm",true,false)==null and app.layer.find_child("PhysicalReturnRecord",true,false).modulate.a==1,"reduced motion immediately presents exact record")
 ck(s.g==before,"reduced motion read-only")
 await snap("05-reduced-motion")
 app.close_panel();await process_frame
 for player in app.find_children("*","AudioStreamPlayer",true,false):player.stop()
 app.queue_free();await process_frame;await process_frame
 print("CONVERGENCE CRISIS REPLAY ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
