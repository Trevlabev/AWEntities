extends SceneTree
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=false;m.state.choose("AWE-004");m.state.g.flags.deployed=true;m.state.visit("motel");m.state.g.x=5;m.state.g.y=8
 m.state.g.recruitAppearance={"base":7,"skin":6,"hair":9,"eyes":3,"jacket":3,"shirt":3,"accessory":2}
 m.load_map();m.handle(m.state.interact("wild61"));await process_frame
 ck(not m.state.direct_exposure_active(),"offer precedes exposure")
 var start=m.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="BEGIN RITUAL")
 ck(start.size()==1,"actual begin control")
 if start.size()!=1:quit(1);return
 start[0].pressed.emit();await process_frame
 # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
 if not m.ritual_direct_controls:
  m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
 ck(m.layer.name=="DirectExposure" and m.state.g.battle==null,"separate rendered Control tree")
 var rear=m.layer.get_node_or_null("RitualRecruitBack")
 ck(rear!=null and rear.texture is AtlasTexture and rear.material is ShaderMaterial,"customized recruit rear atlas and palette")
 ck(m.layer.get_node("RitualThreat").text.contains("PSYCHIC"),"readable telegraph")
 await create_timer(.60).timeout
 var cue=load("res://assets/music/direct_exposure.ogg")
 ck(m.music_key=="direct_exposure" and m.music.playing and m.music.stream.packet_sequence==cue.packet_sequence and not m.spare_music.playing,"actual new Direct Exposure recording plays")
 var direct_stream=m.music
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://direct-exposure-actual.png")
 m.close_panel();await process_frame
 ck(m.state.direct_exposure_active() and m.layer.name=="DirectExposure","escape cannot silently abandon active ritual")
 for cmd in ["ground","attune","anchor","seal"]:
  var b=m.layer.get_node_or_null("RitualAction_"+cmd)
  ck(b is Button and not b.disabled,"actual action "+cmd)
  if b==null:quit(1);return
  b.pressed.emit();await process_frame
  if cmd!="seal":
   ck(m.music==direct_stream and m.music_key=="direct_exposure","ritual step preserves cue")
   ck(m.layer.find_children("KinesisMotion_*","Sprite2D",true,false).size()==1,"committed exposure action plays actual overlay")
  else:ck(m.layer.find_children("KinesisMotion_contained","Sprite2D",true,false).size()==1,"terminal seal animates only confirmed bind")
 ck(not m.state.direct_exposure_active() and m.state.g.party.size()==2 and m.state.g.party[1].id=="AWE-061","native controls award exactly once")
 ck(m.layer.find_children("*","Label",true,false).any(func(l):return l.text.contains("RESONANCE ESTABLISHED")),"clear result")
 var quiet=m.world.get_node_or_null("Objects/Point_wild61")
 ck(quiet!=null and quiet.texture.resource_path.ends_with("map-phone.png"),"settled payphone has physical quiet artwork")
 await create_timer(.60).timeout
 ck(m.music_key=="restricted" and m.music.playing and not m.spare_music.playing,"settled ritual restores existing exploration score")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("DIRECT EXPOSURE UI FAILURES ",failures);quit(1 if failures else 0)
