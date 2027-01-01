extends SceneTree
const Crisis=preload("res://scripts/CrisisSequence.gd")
var failed=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failed+=1;push_error(msg)
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 if im!=null and not im.is_empty():im.save_png("user://numina-"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate()
 root.add_child(app);await process_frame
 app.start_case()
 var p=app.state.map_data().points.filter(func(a):return a.id=="register")[0]
 app.state.g.x=p.x;app.state.g.y=p.y;app.load_map()
 app.show_registration();await process_frame
 ck(app.layer.name=="RecruitCreator","actual registration creator")
 await capture("creator-before")
 for k in ["face","volume","build"]:
  var b=app.layer.find_child("Next_"+k,true,false)
  ck(b!=null,"actual "+k+" selector")
  if b!=null:b.pressed.emit();await process_frame
 var portrait=app.layer.find_child("RecruitPortraitPreview",true,false)
 var sprite=app.layer.find_child("RecruitSpritePreview",true,false)
 for i in [portrait,sprite]:
  ck(i!=null and i.material is ShaderMaterial,"actual shared palette material")
  if i!=null and i.material is ShaderMaterial:
   for key in ["face_shape","hair_volume","body_shape"]:
    ck(i.material.get_shader_parameter(key)==1,"actual shader parameter "+key)
 await capture("creator-shapes")
 app.layer.find_child("RecruitName",true,false).text="Soren Test"
 app.layer.find_child("CommitRecruit",true,false).pressed.emit();await process_frame
 ck(app.state.g.recruitAppearance.face==1 and app.state.g.recruitAppearance.volume==1 and app.state.g.recruitAppearance.build==1,"actual shape choices committed")
 app.close_panel()
 var before=app.state.g.duplicate(true)
 app.reduced_scene_motion=true
 for which in ["archival_alignment","choral_trace"]:
  app.show_pages([{"speaker":"FIELD RECORD","role":"","text":"optical witness","crisis_sequence":which}],app.close_panel);await process_frame
  var seq=app.layer.get_node_or_null("CosmologicalCrisisSequence")
  ck(seq!=null and seq.finished and seq.phase==1.0,"actual reduced-motion settle "+which)
  if seq!=null:ck(seq.bridge.texture!=null and seq.result_note.modulate.a==1.0,"real witness plate and card "+which)
  await capture(which+"-reduced")
  app.close_panel();await process_frame
 ck(app.state.g==before,"new crisis footage no state mutations")
 app.reduced_scene_motion=false
 app.show_pages([{"speaker":"DR. SOREN / COMMS","role":"soren","text":"A witness account.","expression":"skeptical"}],app.close_panel);await process_frame
 ck(app.layer.name=="BureauSpeakerDialogue","native remote Soren dialogue")
 ck(app.layer.find_child("MeridianCommsEmblem",true,false)!=null,"native Meridian presentation")
 ck(app.layer.find_child("ConversationPortrait",true,false)!=null,"native Soren portrait displayed")
 ck(not app.layer.find_child("SpeakerSprite",true,false).visible,"no invented in-room sprite")
 await capture("soren-dialogue")
 app.close_panel()
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("NUMINA RECRUIT UI ",checks," checks / ",failed," failed")
 quit(int(failed>0))
