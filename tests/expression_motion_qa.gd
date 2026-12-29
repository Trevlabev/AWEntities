extends SceneTree
const Actors=preload("res://scripts/KinesisActorBank.gd")
var checks=0
var failures=0
func ck(v:bool,desc:String):
 checks+=1
 if v:print("PASS ",desc)
 else:failures+=1;push_error("FAIL "+desc)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=false;m.text_speed="Slow"
 for role in ["vale","inez","cal","rhea","june","mara","lena","occupant"]:
  for e in ["concern","focused","relieved"]:
   if role=="lena" and e=="focused":continue
   m.show_pages([{"speaker":role,"role":role,"text":"This is an authored expression animation qualification. It must remain readable and the exact expression must not be replaced with neutral artwork.","expression":e}],func():m.close_panel())
   await process_frame
   var face=m.layer.find_child("ConversationPortrait",true,false);var source=face.get_meta("AuthoredPortraitSource","")
   ck(face.texture is AtlasTexture and str(source).ends_with(role+"-"+e+".webp"),"authored expression motion "+role+" "+e)
   var icon=m.layer.find_child("SpeakerSprite",true,false)
   if Actors.data().npc.has(role):ck(icon.get_meta("SpeakerAction","")=="talk","speaker sprite follows text "+role+" "+e)
   if face.texture is AtlasTexture:
    var region=face.texture.region
    await create_timer(.18).timeout
    ck(face.texture.region!=region and face.texture.region.position.y>=1024,"articulation follows active text "+role+" "+e)
    m.advance_conversation();await process_frame;await create_timer(.10).timeout
    ck(face.texture.region.position.y<1024,"idle motion after text reveal "+role+" "+e)
    if Actors.data().npc.has(role):ck(icon.get_meta("SpeakerAction","")=="idle","speaker sprite settles "+role+" "+e)
    var motion=face.get_child(0); motion.set_reduced(true)
    ck(str(face.texture.resource_path)==str(source),"reduced motion restores exact original "+role+" "+e)
   m.close_panel();await process_frame
 m.state.g.recruitAppearance={"base":7,"skin":6,"hair":9,"eyes":3,"jacket":3,"shirt":3,"accessory":2}
 var record=m.state.portable_record()
 m.show_pages([{"speaker":"RECRUIT","role":"recruit","text":"My appearance must remain synchronized during this actual dialogue motion."}],func():m.close_panel());await process_frame
 var user_icon=m.layer.find_child("SpeakerSprite",true,false)
 ck(user_icon.texture is AtlasTexture and user_icon.material is ShaderMaterial and user_icon.get_meta("SpeakerAction","")=="interact","custom recruit uses synchronized action body and mask")
 var mask=user_icon.material.get_shader_parameter("region_mask")
 m.advance_conversation();await process_frame;await create_timer(.15).timeout
 ck(user_icon.get_meta("SpeakerAction","")=="idle" and user_icon.material.get_shader_parameter("region_mask")!=mask,"custom recruit swaps matching idle mask, not default art")
 ck(m.state.portable_record()==record,"dialogue sprite animation preserves actual recruit state")
 m.close_panel();m.queue_free();await process_frame;print("EXPRESSION MOTION ",checks," checks ",failures," failures");quit(1 if failures else 0)
