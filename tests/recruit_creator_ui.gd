extends SceneTree
var failures=0
func ck(v:bool,m:String):
 if v:print("PASS "+m)
 else:failures+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.start_case()
 var p=m.state.map_data().points.filter(func(a):return a.id=="register")[0];m.state.g.x=p.x;m.state.g.y=p.y;m.load_map()
 m.show_registration();await process_frame
 ck(m.layer.name=="RecruitCreator","registration opens unified creator")
 if m.layer.name!="RecruitCreator":m.queue_free();await process_frame;quit(1);return
 var portrait=m.layer.find_child("RecruitPortraitPreview",true,false);var sprite=m.layer.find_child("RecruitSpritePreview",true,false)
 ck(portrait!=null and sprite!=null and portrait.texture!=null and sprite.texture!=null,"both actual live previews present")
 var before=portrait.texture
 var next=m.layer.find_child("Next_base",true,false)
 ck(next!=null and not next.disabled,"eight base looks accessible")
 if next!=null:next.pressed.emit();await process_frame
 ck(portrait.texture!=before,"base change updates rendered portrait")
 var selected=m.layer.find_child("Next_hair",true,false);if selected!=null:selected.pressed.emit();await process_frame
 ck(portrait.material is ShaderMaterial and sprite.material is ShaderMaterial,"palette applied to both actual previews")
 var text=m.layer.find_child("RecruitName",true,false);text.text="Marlow"
 var sign=m.layer.find_child("CommitRecruit",true,false);ck(sign!=null,"submit identity and profile")
 if sign!=null:sign.pressed.emit();await process_frame
 ck(m.state.flag("register") and m.state.g.name=="Marlow" and m.state.g.recruitAppearance.base==1 and m.state.g.recruitAppearance.hair==1,"committed profile and identity through actual buttons")
 m.advance_page();await process_frame
 var dialogue=m.layer.find_child("ConversationPortrait",true,false);var speaker=m.layer.find_child("SpeakerSprite",true,false)
 ck(dialogue!=null and speaker!=null and dialogue.material is ShaderMaterial and speaker.material is ShaderMaterial,"authored recruit dialogue renders selected portrait and matching sprite")
 m.close_panel();m.set_player_frame(1);ck(m.player.texture is AtlasTexture and m.player.material is ShaderMaterial,"walking frame derives same selected portrait profile")
 m.show_menu();await process_frame
 var edit=m.layer.find_child("EditRecruit",true,false)
 ck(edit!=null,"existing players can edit appearance without new game")
 if edit!=null:
  edit.pressed.emit();await process_frame
  var accessory=m.layer.find_child("Next_accessory",true,false);accessory.pressed.emit();await process_frame
  ck(m.state.g.recruitAppearance.accessory==0,"uncommitted edit remains a draft")
  m.layer.find_child("CommitRecruit",true,false).pressed.emit();await process_frame
  ck(m.state.g.recruitAppearance.accessory==1 and m.state.flag("register"),"in-place appearance change preserves registration")
  var loaded=m.state.get_script().new()
  ck(loaded.load_case() and loaded.g.recruitAppearance==m.state.g.recruitAppearance,"edited appearance survives actual campaign save")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await create_timer(.3).timeout;await process_frame;print("RECRUIT UI failures ",failures);quit(1 if failures else 0)
