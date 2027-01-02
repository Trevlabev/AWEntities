extends SceneTree
const S=preload("res://scripts/State.gd")
const P=preload("res://scripts/CrisisPhysicalProps.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func snap(k:String):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func run():
 var s=S.new()
 ck(s.load_case("user://anchor-case.json") and s.return_from_interstice().ok,"actual earned original return")
 var q=s.route(Vector2i(18,6))
 for d in q.steps:
  if not s.step(d.x,d.y):quit(1);return
 ck(s.g.map=="road","native doorway reaches road")
 q=s.route(Vector2i(22,7))
 for d in q.steps:
  if not s.step(d.x,d.y) or s.g.battle!=null:quit(1);return
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=false;a.start_case();a.cancel_cast_intro();await process_frame
 var node=a.world.get_node_or_null("Objects/Point_story-quality-false-distance") as Sprite2D
 ck(node!=null and node.texture==P.tex("survey-sign","base"),"actual intact canonical survey marker")
 if node==null:quit(1);return
 var original=node.texture;var position=node.position;var scale=node.scale;var zoom=a.camera.zoom
 await snap("01-intact-marker")
 q=s.route(Vector2i(25,7))
 for d in q.steps:
  await a.do_step(d)
  if s.g.interference.committed.has("INT-05"):break
 ck(s.g.interference.committed.has("INT-05"),"ordinary movement commits actual event")
 var t=Time.get_ticks_msec()+12000
 var mid=false;var settled=false
 while Time.get_ticks_msec()<t:
  await process_frame
  if node.material is ShaderMaterial and node.get_meta("crisis_bank_animating",false):
   var progress=float(node.material.get_shader_parameter("progress"))
   if progress>.20 and progress<.90 and not mid:
    mid=true;await snap("02-astral-material-unfolding")
  if node.get_meta("crisis_prop_state","")=="astral" and not node.get_meta("crisis_bank_animating",false):
   settled=true;await snap("03-settled-marker");break
 ck(mid and settled and node.texture==P.tex("survey-sign","astral"),"animated transformation settles into actual authored sprite")
 ck(node.position==position and node.scale==scale and original.get_size()==node.texture.get_size(),"same physical location and original scale")
 ck(a.camera.zoom.x>zoom.x*1.5,"motivated actual camera close-up")
 ck(a.world.get_node_or_null("Objects/Interference_relief_INT-05")==null,"no duplicate floating geometric object")
 a.interference_dialogue(S.Interference.by_id("INT-05"));await process_frame
 # Skip only authored dialogue after actual material witness.
 for i in range(24):
  if is_instance_valid(a.cast_intro_layer):a.finish_cast_intro();await process_frame;continue
  if not a.modal:break
  a.advance_page();await process_frame
 var end=Time.get_ticks_msec()+12000
 while Time.get_ticks_msec()<end and (a.modal or a.busy):await process_frame
 ck(not a.modal and a.camera.zoom==zoom,"ordinary view and controls restored")
 ck(node.texture==P.tex("survey-sign","astral"),"settled marker persists after cinematic/dialogue")
 var board=s.route(Vector2i(26,8))
 a.queue=board.steps;a.wanted_point=board.point
 end=Time.get_ticks_msec()+15000
 while Time.get_ticks_msec()<end and (not a.queue.is_empty() or a.busy):await process_frame
 var offer=P.inspect_near(s)
 ck(offer.get("id","")=="road-survey-sign","walk to actual marker")
 if not offer.is_empty():
  if a.modal:a.close_panel();await process_frame
  if not s.g.observations.has("story-quality-false-distance"):
   a.interact_world("story-quality-false-distance");await process_frame
   if a.modal:a.close_panel();await process_frame
  ck(s.g.observations.has("story-quality-false-distance"),"original observation still recoverable")
  a.interact_world("story-quality-false-distance");await process_frame
  ck(a.layer.name=="CrisisPropInspection","actual comparative close-up")
  await snap("04-inspection")
 a.queue_free();await process_frame
 print("MILE MARKER RENDER ",n," checks / ",fail," failures");quit(0 if fail==0 else 1)
