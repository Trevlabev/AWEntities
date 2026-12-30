extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:failures+=1;push_error(what)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=State.new();s.set_ecology_enabled(false);m.state=s;m.reduced_scene_motion=false;m.start_case();m.set_process(false);await process_frame
 var objects=m.world.get_node("Objects")
 var actor=objects.get_node("Point_personnel-staff-one") as Sprite2D
 var start=actor.position;var scale_before=actor.scale
 ck(actor.texture is AtlasTexture and actor.get_meta("staff_actor",false),"actual layered custom staff sprite")
 ck(s.patrol_staff_idle(1),"native idle staff step committed")
 State.DirectorateStaff.project(objects,s,false)
 var target=actor.get_meta("staff_target")
 var tex0=actor.texture
 ck(target!=start and actor.position==start and actor.get_meta("staff_walking",false),"actual controlled walking tween with authoritative destination")
 State.DirectorateStaff.animate(objects,s,.21,false)
 ck(actor.texture!=tex0 or str(actor.get_meta("staff_frame","")).ends_with(":3"),"articulated directional frame advances")
 ck(actor.scale==scale_before,"walking retains optical scale")
 var p=actor.get_meta("point")
 ck(s.point_at(Vector2i(p.x,p.y)).id==p.id and target==Vector2(float(p.x)*24+12,float(p.y)*24+24),"clickable sprite metadata follows the real destination")
 await create_timer(.59).timeout
 ck(actor.position.distance_to(target)<.01 and not actor.get_meta("staff_walking",true),"walk concludes at exact foot anchor")
 s.patrol_staff_idle(2);State.DirectorateStaff.project(objects,s,true)
 ck(actor.position==actor.get_meta("staff_target") and not actor.get_meta("staff_walking",true),"reduced motion uses immediate legal step")
 State.DirectorateStaff.project(objects,s,false)
 ck(objects.get_children().filter(func(n):return n.name=="Point_personnel-staff-one").size()==1,"repeated projection never duplicates actor")
 m.reduced_scene_motion=false;m.set_process(true)
 await create_timer(1.9).timeout
 m.show_menu()
 var before_modal=s.staff_runtime.duplicate(true)
 await create_timer(1.35).timeout
 ck(s.staff_runtime==before_modal,"actual menu modal pauses field routines")
 m.close_panel();m.set_process(false)
 var path=OS.get_environment("TEA_107")
 ck(s.load_case(path),"actual completed consent-led tea-visit record")
 m.state=s;m.start_case();m.set_process(false);await process_frame
 # start_case projects the actual map and all optional witness state.
 ck(s.g.map=="motel","saved player returned to the motel")
 objects=m.world.get_node("Objects")
 var noor=objects.get_node_or_null("Point_occupant") as Sprite2D
 var bird=objects.get_node_or_null("ReturnedPaperBird") as Sprite2D
 ck(noor!=null and noor.visible and noor.texture!=null and noor.get_meta("point").id=="occupant","same canonical witness visibly appears by the tea table")
 ck(bird!=null and bird.visible and bird.texture!=null,"original paper bird visibly returned to Mara")
 for p2 in m.find_children("*","AudioStreamPlayer",true,false):p2.stop()
 m.queue_free();await process_frame
 print("DIRECTORATE LIFE UI ",checks," checks / ",failures," failures");quit(0 if failures==0 else 1)
