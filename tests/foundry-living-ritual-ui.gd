extends SceneTree
const S=preload("res://scripts/State.gd")
var failures=0
var checks=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:failures+=1;push_error(why)
func _initialize():call_deferred("run")
func capture(n:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+n+".png")
func get_entity(m):
 return m.layer.find_child("RitualEntity",true,false)
func actual_pose(node,species:String,action:String):
 return node is TextureRect and node.texture is AtlasTexture and node.texture.atlas.resource_path.ends_with("ritual-motion/"+species+"-front.webp") and node.get_meta("RitualMotionAction","")==action
func press(m,action:String):
 var b=m.layer.find_child("RitualAction_"+action,true,false)
 ck(b is Button and not b.disabled,"native "+action+" control")
 if b is Button and not b.disabled:b.pressed.emit()
 await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for row in [["office","AWE-062"],["astral_gallery","AWE-024"]]:
  var s=S.new();ck(s.load_case("user://witness-mid-"+row[0]+".json"),"older witness save "+row[0])
  m.state=s;m.start_case();m.reduced_scene_motion=false;m.show_direct_exposure();await process_frame
  # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
  if not m.ritual_direct_controls:
   m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
  var entity=get_entity(m);ck(actual_pose(entity,row[1],"idle"),"existing physical encounter receives authored motion "+row[1])
  var snapshot=s.g.duplicate(true);var initial=entity.texture.get_instance_id()
  await create_timer(.30).timeout
  ck(entity.texture.get_instance_id()!=initial,"actual idle frames advance "+row[1])
  ck(s.g==snapshot,"idle animation cannot mutate native state")
  await capture(row[0]+"-idle")
  await press(m,"ground");entity=get_entity(m)
  ck(actual_pose(entity,row[1],"signal" if row[0]=="office" else "press"),"committed exposure invokes species-specific movement")
  ck(s.direct_exposure_details().step==2,"actual relationship step commits exactly once")
  var committed=s.g.duplicate(true)
  await create_timer(.30).timeout
  ck(s.g==committed,"reaction never mutates state")
  await capture(row[0]+"-signal")
  await press(m,"anchor");entity=get_entity(m)
  ck(actual_pose(entity,row[1],"press" if row[0]=="office" else "signal"),"committed counter-exposure uses matching motion")
  ck(s.direct_exposure_details().step==3,"native anchor succeeds")
  await create_timer(.38).timeout
  await capture(row[0]+"-press")
  await press(m,"attune");entity=get_entity(m)
  ck(actual_pose(entity,row[1],"accept"),"attunement uses species-specific acceptance")
  ck(s.direct_exposure_details().step==4,"native attunement succeeds")
  await create_timer(.48).timeout
  await capture(row[0]+"-accept")
  m.reduced_scene_motion=true;m.show_direct_exposure();await process_frame
  entity=get_entity(m);ck(actual_pose(entity,row[1],"idle"),"reduced-motion still has correct authored appearance")
  var still=entity.texture.get_instance_id();await create_timer(.30).timeout
  ck(entity.texture.get_instance_id()==still,"reduced-motion does not animate")
  await press(m,"seal")
  ck(not s.direct_exposure_active() and s.g.directExposure.resolved.has(row[0]+(":"+"wild62" if row[0]=="office" else ":"+"gallery-wild24")),"native binding still succeeds")
  await capture(row[0]+"-bound")
 m.queue_free();await process_frame
 print("LIVING RITUAL UI ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
