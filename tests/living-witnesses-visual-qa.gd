extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func capture(n:String):
 await create_timer(.22).timeout
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+n+".png")
func display_page(app,rows:Array,role:String,word:String,name:String):
 var selected=rows.filter(func(p):return p.get("role","")==role and word in str(p.text))
 ck(not selected.is_empty(),name+" authored page exists")
 if selected.is_empty():return
 app.show_pages([selected[0]],app.close_panel)
 await process_frame
 ck(app.layer.find_child("ConversationPortrait",true,false)!=null,name+" canonical portrait visible")
 if app.dialogue_text!=null:
  if app.dialogue_reveal and app.dialogue_reveal.is_valid():app.dialogue_reveal.kill()
  app.dialogue_text.visible_characters=-1
  ck(app.dialogue_text.text==selected[0].text,name+" complete actual dialogue")
 await capture(name)
 app.close_panel()
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true
 var s=app.state
 ck(s.load_case("user://chapter2-earned-echolet-manifested.json"),"genuinely earned Refrain save")
 app.start_case();await process_frame
 app.show_research_archive("recovered","","AWE-082");await process_frame
 ck(app.layer.name=="ResearchArchive" and app.layer.find_child("RegisteredSpecimenIllustration",true,false)!=null,"actual recovered Refrain dossier has canonical art")
 ck(s.dossier_record("AWE-082").passages.all(func(p):return not p.redacted),"evolution legitimately declassifies prose")
 await capture("refrain-research-archive")
 app.close_panel()
 ck(s.load_case("user://return-heart-exit.json") and s.return_from_heart().ok,"earned Astral return")
 app.start_case();await process_frame
 var rows=s.vestigia_return_pages()
 await display_page(app,rows,"vale","test window","vale-independent-experiment")
 await display_page(app,rows,"rao","exclusive custody","rao-custody-conflict")
 ck(s.load_case("user://fabula-optional-complete.json"),"earned prologue conclusion")
 app.start_case();await process_frame
 var e=s.interference_postcredits("user://visual-actual-crisis.json")
 ck(e.id=="INT-10","postcredit crisis committed natively")
 app.load_map();await process_frame
 ck(app.world.get_node_or_null("FloorDetails/Interference_floor_INT-10")!=null,"actual persistent physical incursion")
 rows=S.Interference.pages(s,e)
 await display_page(app,rows,"vale","paving","vale-physical-crisis")
 await display_page(app,rows,"june","not going back","june-crisis-choice")
 ck(s.interference_acknowledge("INT-10","user://visual-actual-crisis.json"),"acknowledge witnessed crisis")
 var next=s.start_next_chapter("ordinary","user://visual-actual-crisis.json")
 ck(next.ok,"native transition into Ordinary Hours")
 await display_page(app,next.pages,"vale","testable hypothesis","vale-chapter-bridge")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("LIVING WITNESSES VISUAL ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
