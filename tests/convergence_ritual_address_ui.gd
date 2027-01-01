extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func shot(name:String):
 await process_frame;await RenderingServer.frame_post_draw
 var rootdir=OS.get_environment("EVIDENCE")
 if not rootdir.is_empty():root.get_texture().get_image().save_png(rootdir+"/"+name+".png")
func press(m,name:String):
 var b=m.layer.get_node_or_null("RitualAction_"+name)
 ck(b is Button and not b.disabled,"actual reachable control "+name)
 if b!=null:b.pressed.emit()
 await process_frame
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("ARCHIVE_FIXTURE")),"load actual Astral Archive journey")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.state=s;m.start_case();m.reduced_scene_motion=true
 s.set_ecology_enabled(false)
 var pts=s.field_points().filter(func(p):return p.id=="wild101")
 if pts.is_empty():quit(1);return
 var route=s.route(Vector2i(pts[0].x,pts[0].y))
 for d in route.steps:s.step(d.x,d.y)
 m.load_map();m.handle(s.interact("wild101"));await process_frame
 var begin=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BEGIN RITUAL")
 ck(begin.size()==1,"actual Hingelet admission")
 if begin.size()!=1:quit(1);return
 begin[0].pressed.emit();await process_frame
 # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
 if not m.ritual_direct_controls:
  m.layer.get_node("RitualInputMode").pressed.emit();await process_frame
 ck(m.layer.name=="DirectExposure" and s.direct_exposure_details().mode=="relation:v3","ritual mode shown in actual scene")
 await shot("01-hingelet-ritual")
 await press(m,"observe")
 var before=s.g.duplicate(true)
 await press(m,"inscribe")
 ck(s.g==before and m.layer.get_node_or_null("RitualAction_inscribe_archive")!=null,"address picker opens without committing a turn")
 await shot("02-hingelet-address-picker")
 await press(m,"address_back")
 ck(s.g==before and m.layer.get_node_or_null("RitualAction_inscribe")!=null,"back to ritual without exposure or fatigue")
 await press(m,"inscribe");await press(m,"inscribe_directorate")
 ck(s.direct_exposure_details().step==0 and m.layer.get_node("RitualFeedback").text.contains("borrowed memory"),"wrong address yields understandable feedback")
 await shot("03-hingelet-wrong-address")
 await press(m,"inscribe");await press(m,"inscribe_archive")
 ck(s.direct_exposure_details().step==1,"observed archive selection establishes address")
 for cmd in ["ground","attune","anchor","seal"]:await press(m,cmd)
 ck(not s.direct_exposure_active() and s.g.directExposure.resolved.has("astral_archive:wild101"),"actual UI completes ritual")
 await shot("04-hingelet-bound")
 print("CONVERGENCE RITUAL UI ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
