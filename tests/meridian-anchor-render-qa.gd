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
 var s=S.new();ck(s.load_case("user://visitor-case.json"),"actual prior filed visitor receipt")
 var route=s.route(Vector2i(14,19))
 ck(not route.is_empty() and not route.steps.is_empty(),"real approach route to return anchor")
 if route.is_empty() or route.steps.is_empty():quit(1);return
 var steps=route.steps.duplicate();var final_step=steps.pop_back()
 for d in steps:
  if not s.step(d.x,d.y):quit(1);return
 ck(not s.meridian_anchor_offer(),"witness not admitted before walking")
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=false;a.start_case();a.cancel_cast_intro();await process_frame
 var anchor=a.world.get_node_or_null("Objects/Point_interstice-return") as Sprite2D
 ck(anchor!=null and anchor.texture!=null,"actual existing return anchor")
 if anchor==null:quit(1);return
 var original=anchor.texture;var pos=anchor.position;var scale=anchor.scale;var zoom=a.camera.zoom
 await snap("01-original-anchor")
 a.do_step(final_step)
 var seen=false;var settle=false;var timer=Time.get_ticks_msec()+14000
 while Time.get_ticks_msec()<timer:
  await process_frame
  if anchor.material is ShaderMaterial and anchor.get_meta("meridian_anchor_pending",false):
   var progress=anchor.material.get_shader_parameter("progress")
   if progress>.3 and progress<.8 and not seen:
    seen=true;await snap("02-physical-split")
  if anchor.get_meta("meridian_anchor_state","")=="divided" and not a.busy:
   settle=true;break
 ck(seen and settle and s.g.observations.has(S.MERIDIAN_ANCHOR_ID),"actual camera close shot and visible material split committed")
 ck(anchor.texture!=original and anchor.position==pos and anchor.scale==scale and anchor.material==null,"changed actual prop, original footprint, no permanent shader")
 ck(a.camera.zoom==zoom and a.hud.visible,"camera and HUD restored")
 await snap("03-settled-and-dialogue")
 a.close_panel();await process_frame
 ck(a.field_context_action().point.id=="interstice-return","ordinary return target remains")
 var original_relation=s.g.vestibule.projection.duplicate(true)
 a.use_near()
 timer=Time.get_ticks_msec()+18000
 while Time.get_ticks_msec()<timer:
  await process_frame
  if not a.busy and s.g.map==original_relation.map:break
 ck(s.g.map==original_relation.map and s.position()==Vector2i(original_relation.x,original_relation.y) and s.g.vestibule.projection==null,"actual field interaction returns to original body")
 await snap("04-original-position")
 a.queue_free();await process_frame
 print("ANCHOR RENDER ",n," checks / ",f," failures");quit(0 if f==0 else 1)
