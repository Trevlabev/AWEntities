extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
 else:print("PASS ",msg)
func run():
 var s=State.new()
 ck(s.load_case("user://return-archive-before.json"),"earned archive fixture")
 var r=s.astral_puzzle_action("archive","substituted")
 ck(r.ok and r.pages[0].crisis_sequence=="route","actual correlative event triggers dramatic witness")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame
 var stable=s.g.duplicate(true)
 app.show_pages(r.pages,app.close_panel);await process_frame
 ck(app.layer.name=="CrisisWitness","full-frame route visualization")
 var seq=app.layer.get_node("CosmologicalCrisisSequence")
 ck(seq.bridge.texture!=null and seq.bridge.material!=null,"actual canonical art and shader attached")
 var next=app.layer.get_node("CrisisContinue")
 ck(not seq.finished and next.text=="SKIP ANIMATION","finite animation supports skip")
 next.pressed.emit();await process_frame
 ck(seq.finished and seq.phase==1.0 and next.text=="CONTINUE","skip reveals final settled evidence")
 ck(s.g==stable,"skip has no gameplay authority")
 next.pressed.emit();await process_frame
 ck(app.layer.name=="BureauSpeakerDialogue","next page preserves character scene")
 app.close_panel();await process_frame
 ck(s.load_case("user://return-heart-exit.json") and s.return_from_heart().ok,"earned return route")
 app.load_map();await process_frame
 # Using actual canonical event pages, not a fabricated scene.
 var pages=s.vestigia_return_pages()
 ck(pages.filter(func(p):return str(p.speaker).begins_with("ANIKA RAO")).size()==6 and pages.filter(func(p):return str(p.text).contains("Anika Rao, Meridian")).size()==1,"single expanded Rao introduction")
 var before=s.g.duplicate(true)
 app.reduced_scene_motion=true
 app.show_pages(pages.filter(func(p):return p.get("crisis_sequence","")=="independent"),app.close_panel);await process_frame
 seq=app.layer.get_node("CosmologicalCrisisSequence");ck(seq.finished and seq.phase==1.0 and seq.right_note.modulate.a==1.0 and seq.result_note.modulate.a==1.0,"reduced motion shows both independent results immediately")
 ck(s.g==before,"reduced motion does not commit Astral acknowledgement")
 app.close_panel();await process_frame
 ck(s.load_case("user://fabula-optional-complete.json") and State.EpisodeConclusion.ready(s),"earned temporal revelation fixture")
 app.load_map();await process_frame
 var ending=State.EpisodeConclusion.pages(s)
 app.show_pages(ending.filter(func(p):return p.get("crisis_sequence","")=="time"),app.close_panel);await process_frame
 seq=app.layer.get_node("CosmologicalCrisisSequence");ck(seq.finished and seq.date.text=="TOMORROW","actual future-record date remains represented")
 app.close_panel();await process_frame
 ck(s.load_case("user://ordinary-panel-before.json"),"earned controlled designation fixture")
 app.load_map();await process_frame
 var event=s.ordinary_hours_action("ordinary-panel","test","user://office-animation-qa.json")
 ck(event.ok and s.g.ordinaryHours.phase=="manifested","actual supervised test creates manifestation")
 app.reduced_scene_motion=false
 app.show_pages(event.pages.filter(func(p):return p.get("crisis_sequence","")=="office"),app.close_panel);await process_frame
 seq=app.layer.get_node("CosmologicalCrisisSequence")
 ck(seq.stage=="office" and seq.bridge.texture!=null and seq.shader_material.get_shader_parameter("closed_wall")!=null,"matched original before and after plates attached")
 seq.finish_now();ck(seq.phase==1.0,"actual office reveal settles")
 app.close_panel();await process_frame
 ck(s.load_case("user://ordinary-resolution-before.json"),"earned peaceful resolution at Personnel")
 app.load_map();await process_frame
 var ending_result=s.ordinary_hours_action("ordinary-personnel","close","user://office-music-qa.json")
 ck(ending_result.ok and ending_result.pages[0].music_cue=="ordinary_returned","actual closing scene requests new recording")
 app.refresh_available_music();app.show_pages(ending_result.pages,app.close_panel);await process_frame
 ck(app.available_music.has("ordinary_returned") and app.music_key=="ordinary_returned" and app.music.stream is AudioStreamOggVorbis and not app.music.stream.loop and app.music.playing,"new recording genuinely plays as a finite narrative cue")
 app.close_panel();await process_frame
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("CRISIS WITNESS ",checks," checks / ",failures," failures");quit(1 if failures else 0)
