extends SceneTree
var passed=0
var failed=0
func ck(ok:bool,label:String):
 if ok:passed+=1;print("PASS ",label)
 else:failed+=1;printerr("FAIL ",label)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state.new_case();app.start_case();await process_frame
 var continuation=[0]
 for role in ["officer","vale","june","rao","mara","theo","lena","soren"]:
  var before=app.state.g.flags.duplicate(true)
  ck(app.show_cast_intro(role,func():continuation[0]+=1,false),"actual "+role+" cinematic overlay")
  if not is_instance_valid(app.cast_intro_layer):quit(1);return
  var card=app.cast_intro_layer
  ck(card.get_node("CastPortrait").texture!=null and card.get_node("CastIdentityBlock/CastDescription").text.length()>15 and card.get_node("CastIdentityBlock/CastQuote").text.length()>10,"canonical portrait and readable title/description/quote "+role)
  if role=="officer":
   await create_timer(.20).timeout
   await capture("cast-officer-swipe")
  await create_timer(.95).timeout
  await capture("cast-"+role)
  card.get_node("ContinueCastIntro").pressed.emit();await process_frame
  ck(not is_instance_valid(app.cast_intro_layer) and app.state.g.flags==before and not app.state.cast_intro_available(role),"continuation and non-repetition "+role)
 ck(continuation[0]==8,"each one-shot card completes exactly one callback")
 # Actual first admission in the current flow, not merely the card preview.
 app.state.new_case();app.start_case();await process_frame
 var route=app.state.route(Vector2i(7,5))
 for d in route.steps:app.state.step(d.x,d.y)
 app.load_map();await process_frame
 app.interact_world("register");await process_frame
 if DisplayServer.get_name()!="headless":
  ck(is_instance_valid(app.cast_intro_layer) and app.cast_intro_role=="officer","ordinary registration opens actual Mercer card")
  app.finish_cast_intro();await process_frame
  ck(app.layer.name=="RecruitCreator","held action resumes exact character creator")
 else:ck(app.layer.name=="RecruitCreator","headless native flow skips motion")
 app.close_panel()
 ck(app.state.load_case("user://return-switch-offer.json"),"earned real Astral return record")
 app.start_case();await process_frame
 # Use the actual authored dialogue pages; advance through first incoming contact.
 var original=app.state.vestigia_return_pages()
 var found=false
 for p in original:
  if p.get("role","")=="rao":
   app.show_pages([p],app.close_panel);await process_frame
   if DisplayServer.get_name()!="headless":
    ck(is_instance_valid(app.cast_intro_layer) and app.cast_intro_role=="rao","real Meridian narrative page opens Rao card")
    app.finish_cast_intro();await process_frame
    ck(app.layer.name=="BureauSpeakerDialogue","Rao's same line resumes after cinematic")
   else:ck(app.layer.name=="BureauSpeakerDialogue","headless original Rao dialogue intact")
   found=true;break
 ck(found,"actual Rao story page located")
 print("CAST UI ",passed,"/",passed+failed);quit(int(failed>0))
