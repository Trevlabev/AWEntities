extends SceneTree
const S=preload("res://scripts/State.gd")
const A=preload("res://scripts/RecruitAppearance.gd")
const B=preload("res://scripts/KinesisActorBank.gd")
var fails=0
var checks=0
func ck(v:bool,why:String):
 checks+=1
 if v:print("PASS ",why)
 else:fails+=1;push_error(why)
func _initialize():call_deferred("run")
func capture(n:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+n+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=S.new();ck(s.load_case("user://witness-choice-office.json"),"existing test record loads")
 var p=A.default();ck(s.set_recruit_appearance(p),"default preserved canonical ID")
 m.state=s;m.start_case();m.reduced_scene_motion=false;await process_frame
 for d in A.DIRECTIONS:
  s.g.dir=d
  m.world_time=0.0;m.set_player_frame(0);await process_frame
  ck(m.player.texture is AtlasTexture and m.player.material is ShaderMaterial,"actual painted default idle "+d)
  ck(m.player.texture.region==B.recruit_frame(0,d,"idle",B.recruit_index(0,"idle",m.world_time)).region,"native atlas selected "+d)
  await capture("overworld-"+d)
  m.set_player_frame(1);await process_frame
  ck(m.player.get_meta("VitalisAction")=="walk","actual gait selected "+d)
  await capture("walk-"+d)
 var prior=s.g.duplicate(true);prior.erase("recruitAppearance")
 p.skin=6;p.hair=9;p.jacket=4;p.eyes=3;p.shirt=6;p.accessory=1
 ck(s.set_recruit_appearance(p),"existing custom options")
 var after=s.g.duplicate(true);after.erase("recruitAppearance")
 ck(after==prior,"visual customization leaves gameplay unchanged")
 m.set_player_frame(0);await capture("overworld-custom")
 var t=S.new();ck(t.load_case("user://witness-mid-office.json"),"existing active direct ritual survives load")
 ck(t.recruit_appearance()==A.default(),"legacy record missing appearance resolves to canonical default")
 m.state=t;m.start_case();await process_frame
 ck(m.layer.name=="DirectExposure","old ritual opens in actual native presentation")
 for action in ["idle","interact","brace","stagger","project"]:
  m.show_direct_exposure("",action);await process_frame
  var icon=m.layer.find_child("RitualRecruitBack",true,false)
  ck(icon is TextureRect and icon.texture is AtlasTexture and icon.material is ShaderMaterial,"actual ritual action atlas "+action)
  await create_timer(.29).timeout
  await capture("ritual-"+action)
 ck(not t.set_recruit_appearance(p),"active ritual never permits cosmetic mutation")
 # Simulate an already-customized save entering this same ritual before loading.
 var authored=t.g.duplicate(true);authored.recruitAppearance=p
 var file=FileAccess.open("user://painted-preexisting-profile.json",FileAccess.WRITE);file.store_string(JSON.stringify({"native_version":1,"case":authored}));file.close()
 var c=S.new();ck(c.load_case("user://painted-preexisting-profile.json") and c.recruit_appearance()==p,"preexisting customized ritual record loads")
 t=c;m.state=t;m.start_case();m.show_direct_exposure("","project");await create_timer(.29).timeout
 await capture("ritual-custom")
 ck(t.save_case("user://painted-check.json"),"native save")
 var r=S.new();ck(r.load_case("user://painted-check.json") and r.recruit_appearance()==p and r.direct_exposure_active(),"older ritual + independent customization survive roundtrip")
 m.queue_free();await process_frame
 print("FOUNDRY UI ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
