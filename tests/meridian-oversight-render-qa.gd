extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func snap(k:String):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func run():
 var s=S.new();ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"genuine anchor witness and actual body return")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=false;a.start_case();a.cancel_cast_intro();await process_frame
 var actor=a.world.get_node_or_null("Objects/Point_"+S.MERIDIAN_OVERSIGHT_POINT) as Sprite2D
 ck(actor!=null and actor.visible,"actual in-person Rao field sprite")
 if actor==null:quit(1);return
 var frames={actor.frame:true};var xs=[actor.position.x];var until=Time.get_ticks_msec()+9000;var moving=false
 while Time.get_ticks_msec()<until:
  await process_frame
  frames[actor.frame]=true;xs.append(actor.position.x)
  if a.busy and frames.size()>=2 and not moving:
   moving=true;await snap("01-rao-walking")
  if moving and not a.busy:break
 ck(moving and frames.size()>=2 and xs.max()-xs.min()>20 and actor.hframes==4 and actor.vframes==4,"articulated gait and actual movement from road access")
 if not moving:quit(1);return
 await snap("02-rao-arrived")
 var p=actor.get_meta("point");var route=s.route(Vector2i(p.x,p.y))
 ck(not route.is_empty(),"physical route to actual visitor")
 for d in route.steps:
  await a.do_step(d)
 ck(s.nearby(S.MERIDIAN_OVERSIGHT_POINT),"actual player movement reaches meeting")
 a.interact_world(S.MERIDIAN_OVERSIGHT_POINT);await process_frame
 var stage_until=Time.get_ticks_msec()+25000
 while Time.get_ticks_msec()<stage_until and not a.modal and not is_instance_valid(a.cast_intro_layer):await process_frame
 if is_instance_valid(a.cast_intro_layer):a.finish_cast_intro();await process_frame
 ck(s.g.observations.has(S.MERIDIAN_OVERSIGHT_ID) and a.modal and actor.visible,"real contact commits hearing and actor remains during scene")
 ck(a.world.has_node("Objects/Point_meridian-hearing-vale"),"Vale is present in person, not disembodied dialogue")
 await snap("03-in-person-hearing")
 var seen_pages=0
 for i in range(24):
  if is_instance_valid(a.cast_intro_layer):a.finish_cast_intro();await process_frame;continue
  if not a.modal:break
  a.advance_page();await process_frame;seen_pages+=1
  if a.busy and not a.modal:break
 until=Time.get_ticks_msec()+9000;var departed=false
 while Time.get_ticks_msec()<until:
  await process_frame
  if not a.busy and not actor.visible:
   departed=true;break
 ck(departed and seen_pages>=7,"hearing concludes with actual actor exit and no stale contact")
 await snap("04-operations-after-hearing")
 var paper=a.world.get_node_or_null("Objects/Point_story-caseboard/MeridianPetitionCopy")
 ck(paper!=null and paper.visible,"petition is physically attached to existing board")
 var route_board=s.route(Vector2i(4,5))
 a.queue=route_board.steps;a.wanted_point=route_board.point
 var until_board=Time.get_ticks_msec()+25000
 while Time.get_ticks_msec()<until_board and not a.modal:await process_frame
 ck(s.meridian_petition_at_board(),"ordinary routed approach to existing board")
 var buttons=a.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="READ PETITION")
 ck(buttons.size()==1,"board preserves separate original and petition")
 if not buttons.is_empty():
  buttons[0].pressed.emit();await process_frame
  ck(a.layer.name=="InstitutionalRecord","native archive reading surface opens from board")
  await snap("05-petition-copy")
 a.queue_free();await process_frame
 print("OVERSIGHT RENDER ",n," checks / ",f," failures");quit(0 if f==0 else 1)
