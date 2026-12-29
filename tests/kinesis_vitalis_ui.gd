extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0
func ck(v:bool,msg:String):
 if v:print("PASS "+msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=State.new()
 if not s.load_case("user://four-affinity-bound-AWE-049.json"):push_error("real field record missing");quit(1);return
 if not s.set_recruit_appearance({"base":3,"skin":5,"hair":2,"eyes":3,"jacket":2,"shirt":4,"accessory":1}):push_error("valid customized appearance rejected");quit(1);return
 app.state=s;app.start_case();await process_frame
 var sprite=app.player
 ck(sprite.get_meta("VitalisAction","")=="idle","actual recruit uses VITALIS body atlas")
 ck(sprite.texture is AtlasTexture and sprite.texture.atlas.resource_path.contains("kinesis_iii/vitalis"),"real world sprite asset")
 var original=s.portable_record();var body=sprite.texture
 app.set_player_frame(1)
 ck(sprite.get_meta("VitalisAction","")=="walk" and sprite.texture.atlas.resource_path.ends_with("-base-walk.webp"),"actual walk atlas")
 ck(sprite.material!=null and sprite.material.get_shader_parameter("region_mask").resource_path.ends_with("-mask-walk.webp"),"walk mask stays synchronized")
 ck(s.portable_record()==original,"presentation does not move recruit or change appearance")
 app.reduced_scene_motion=true;app.set_player_frame(1)
 ck(sprite.get_meta("VitalisAction","")=="idle","reduced motion uses static idle")
 ck(sprite.texture.region.position.x==0,"first static frame")
 app.reduced_scene_motion=false
 var icon=TextureRect.new();root.add_child(icon);app.animate_speaker(icon,"rhea","talk");await process_frame
 ck(icon.texture is AtlasTexture and icon.texture.atlas.resource_path.ends_with("rhea-talk.webp"),"authored dialogue speaker strip")
 var face=app.speaker_portrait("rhea","neutral")
 ck(face!=null and not (face is AtlasTexture),"existing high detail rendered portrait retained")
 print("VITALIS ACTUAL UI failures ",fails);quit(1 if fails else 0)
