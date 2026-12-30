extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func shot(name:String):
 await process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  if not OS.get_environment("EVIDENCE").is_empty():root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("HEART_FIXTURE")) and s.return_from_heart().ok,"actual earned Astral return")
 if s.g.map!="lab":quit(1);return
 var p=s.map_data().points.filter(func(n):return n.id=="return-switch")[0]
 var route=s.route(Vector2i(p.x,p.y))
 for d in route.steps:s.step(d.x,d.y)
 var r=s.interact("return-switch")
 ck(r.get("kind","")=="liminalAstralReturn","mandatory lab return branch admitted")
 var pages=r.pages
 ck(pages.size()>10 and pages[0].text.contains("test window") and pages[1].crisis_sequence=="independent","visible anomaly precedes technical interpretation")
 ck(pages.filter(func(x):return str(x.speaker).begins_with("ANIKA RAO")).size()==6 and pages.any(func(x):return str(x.text).contains("signed the stop order")),"canonical Rao identity, actual personal stake")
 ck(pages.any(func(x):return str(x.text).contains("aren't connected to your array")) and pages.any(func(x):return str(x.text).contains("copy your system can't revise")),"independent measurement and opposing custody agenda")
 var prior=s.g.duplicate(true)
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.start_case();await process_frame
 app.reduced_scene_motion=false
 app.show_pages(pages.filter(func(x):return x.get("crisis_sequence","")=="independent"),app.close_panel);await process_frame
 ck(app.layer.name=="CrisisWitness","native cinematic stage")
 var seq=app.layer.get_node("CosmologicalCrisisSequence")
 ck(is_instance_valid(seq.independent_film) and seq.independent_film.is_playing(),"new rendered cinematic actually plays")
 await create_timer(3.2).timeout;await shot("01-meridian-crisis-film")
 var next=app.layer.get_node("CrisisContinue");next.pressed.emit();await process_frame
 ck(seq.finished and not seq.independent_film.visible and seq.bridge.visible and seq.result_note.modulate.a==1.0,"skip reveals final illustration and retained results")
 ck(s.g==prior,"animation and skip do not mutate canonical case")
 await shot("02-meridian-crisis-settled")
 next.pressed.emit();await process_frame
 app.reduced_scene_motion=true
 app.show_pages(pages.filter(func(x):return x.get("crisis_sequence","")=="independent"),app.close_panel);await process_frame
 seq=app.layer.get_node("CosmologicalCrisisSequence")
 ck(seq.finished and seq.phase==1.0 and seq.right_note.modulate.a==1.0 and seq.result_note.modulate.a==1.0,"reduced-motion shows final evidence immediately")
 ck(s.g==prior,"reduced motion no mutation")
 app.close_panel();await process_frame
 var rao=pages.filter(func(x):return x.get("illustration","")=="meridian-rao")
 app.show_pages(rao,app.close_panel);await process_frame
 ck(app.layer.name=="BureauSpeakerDialogue" and app.layer.get_node_or_null("MeridianScenePlate")!=null,"Rao's canonical full scene artwork visible during dialogue")
 await shot("03-meridian-rao-scene")
 print("CONVERGENCE MERIDIAN ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
