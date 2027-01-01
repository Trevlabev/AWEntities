extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:failures+=1;push_error(why)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func press(m,name:String):
 var b=m.layer.find_child(name,true,false)
 ck(b is Button and not b.disabled,"reachable native control "+name)
 if b is Button and not b.disabled:b.pressed.emit()
 await process_frame
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for item in [["return-before-rupture.json","office","wild62","inscribe_cadence","inscribe_voice"],["return-gallery-bridge.json","astral_gallery","gallery-wild24","inscribe_origin","inscribe_appearance"]]:
  var s=S.new();ck(s.load_case("user://"+item[0]),"earned case loads "+item[1]);s.set_ecology_enabled(false)
  if s.g.map!=item[1]:
   for d in s.map_data().doors:
    if d.to==item[1]:ck(go(s,Vector2i(d.x,d.y)) and s.g.map==item[1],"native door "+item[1]);break
  var pts=s.field_points().filter(func(p):return p.id==item[2])
  if pts.is_empty():ck(false,"actual wild point available");continue
  ck(go(s,Vector2i(pts[0].x,pts[0].y)) and s.nearby(item[2]),"ordinary route to individual "+item[1])
  m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
  m.show_field_reading(item[2]);await process_frame
  var b=m.layer.find_child("FieldDirectRitual",true,false)
  ck(b is Button and b.disabled,"direct path is discoverable but requires a reading")
  if not b is Button:continue
  await press(m,"FieldObserve")
  b=m.layer.find_child("FieldDirectRitual",true,false)
  ck(b is Button and not b.disabled,"field evidence enables direct path")
  await capture(item[1]+"-choice")
  await press(m,"FieldDirectRitual")
  var begin=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BEGIN RITUAL")
  ck(begin.size()==1,"actual contextual direct exposure confirmation")
  if begin.size()!=1:continue
  begin[0].pressed.emit();await process_frame
  # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
  if not m.ritual_direct_controls:
   m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
  ck(m.layer.name=="DirectExposure" and s.direct_exposure_details().get("mode")=="relation:v4","native direct witness encounter")
  await press(m,"RitualAction_observe")
  var prior=s.g.duplicate(true)
  await press(m,"RitualAction_inscribe")
  ck(s.g==prior and m.layer.get_node_or_null("RitualAction_"+item[3])!=null,"interpretation selector opens without consuming a turn")
  await capture(item[1]+"-interpretation")
  await press(m,"RitualAction_address_back")
  ck(s.g==prior,"back has no exposure cost")
  await press(m,"RitualAction_inscribe")
  await press(m,"RitualAction_"+item[4])
  ck(s.direct_exposure_details().step==0 and not m.layer.get_node("RitualFeedback").text.is_empty(),"wrong choice has explanatory feedback, no progress")
  await capture(item[1]+"-wrong")
  await press(m,"RitualAction_inscribe")
  await press(m,"RitualAction_"+item[3])
  ck(s.direct_exposure_details().step==1,"evidence comparison establishes fact")
  for a in ["ground","anchor","attune","seal"]:await press(m,"RitualAction_"+a)
  ck(s.g.directExposure.resolved.has(item[1]+":"+item[2]),"player obtains original creature through actual presentation")
  await capture(item[1]+"-bound")
 m.queue_free();await process_frame
 print("DIRECT WITNESS UI ",checks," checks / ",failures," failures")
 quit(int(failures>0))
