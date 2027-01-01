extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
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
func go(s,target:Vector2i)->bool:
 if s.position()==target:return true
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func press(m,action:String):
 var b=m.layer.find_child("RitualAction_"+action,true,false)
 ck(b is Button and not b.disabled,"native "+action+" control")
 if b is Button and not b.disabled:b.pressed.emit()
 await process_frame
func body(m,species:String,motion:String):
 var e=m.layer.get_node_or_null("RitualEntity")
 return e is TextureRect and e.texture is AtlasTexture and e.texture.atlas.resource_path.ends_with("ritual-motion/"+species+"-front.webp") and e.get_meta("RitualMotionAction","")==motion
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for row in [["return-before-rupture.json","wild61","AWE-061","motel:wild61"],["return-archive-before.json","wild101","AWE-101","astral_archive:wild101"]]:
  var s=S.new();ck(s.load_case("user://"+row[0]),"actual earlier campaign case")
  s.set_ecology_enabled(false)
  var pts=s.field_points().filter(func(p):return p.id==row[1])
  ck(pts.size()==1,"existing direct individual");if pts.size()!=1:continue
  ck(go(s,Vector2i(pts[0].x,pts[0].y)) and s.nearby(row[1]),"actual world route to direct individual")
  m.state=s;m.start_case();m.reduced_scene_motion=false;await process_frame
  m.handle(s.interact(row[1]));await process_frame
  var begin=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BEGIN RITUAL")
  ck(begin.size()==1,"existing direct encounter offered")
  if begin.size()!=1:continue
  begin[0].pressed.emit();await process_frame
  # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
  if not m.ritual_direct_controls:
   m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
  ck(s.direct_exposure_active() and body(m,row[2],"idle"),"authored idle motion on original direct encounter")
  await capture(row[2]+"-idle")
  if row[2]=="AWE-101":
   await press(m,"observe");await press(m,"inscribe");await press(m,"inscribe_archive")
   ck(s.direct_exposure_details().step==1,"existing Hingelet address still attested")
  await press(m,"ground")
  ck(body(m,row[2],"signal") or body(m,row[2],"press"),"native exposure animates the canonical entity")
  await create_timer(.3).timeout
  await capture(row[2]+"-response")
  await press(m,"attune")
  ck(body(m,row[2],"accept"),"attunement uses unique acceptance pose")
  await create_timer(.45).timeout;await capture(row[2]+"-accept")
  await press(m,"anchor");await press(m,"seal")
  ck(not s.direct_exposure_active() and s.g.directExposure.resolved.has(row[3]),"native completion preserved")
 var switch=S.new();ck(switch.load_case("user://return-switch-mid.json") and switch.direct_exposure_active(),"existing active artifact receipt still loads")
 m.state=switch;m.start_case();await process_frame
 var node=m.layer.get_node_or_null("RitualEntity")
 ck(node is TextureRect and not node.has_meta("RitualMotionAction"),"Return Switch retains original physical artifact art")
 await capture("return-switch-unchanged")
 m.queue_free();await process_frame
 print("LEGACY RITUAL UI ",checks," checks / ",fails," failures");quit(1 if fails else 0)
