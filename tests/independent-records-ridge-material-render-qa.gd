extends SceneTree
const S=preload("res://scripts/State.gd")
var n=0
var fail=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func snap(k:String):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+k+".png")
func app_from(s):
 var a=load("res://scenes/Main.tscn").instantiate();root.add_child(a);await process_frame
 a.state=s;a.reduced_scene_motion=false;a.start_case();a.cancel_cast_intro();await process_frame
 return a
func run():
 var s=S.new()
 ck(s.load_case("user://ridge-witness-before.json"),"genuine earned new chapter comparison ready")
 ck(s.g.deadAirChapter.phase=="collecting" and s.g.deadAirChapter.records.size()==3,"all native independent source records retained")
 var m=s.map_data().duplicate(true)
 var a=await app_from(s)
 var reel=a.world.get_node_or_null("Objects/Obstacle_13") as Sprite2D
 ck(reel!=null and reel.texture!=null,"actual native terrain object")
 if reel==null:quit(2);return
 var orig=reel.texture;var scale_before=reel.scale;var at=reel.position;var normal_zoom=a.camera.zoom
 ck(not s.g.observations.has("ridge-material-witness") and not reel.has_meta("ridge_material_state"),"unearned manifestation not invented")
 a.camera.position=a.field_camera_target(reel.position)
 await snap("01-reel-before")
 a.interact_world("chapter2-compare");await process_frame
 var btn=a.layer.get_node_or_null("Chapter2Action_conditional") as Button
 ck(btn!=null and not btn.disabled,"actual correct Chapter II comparison control")
 await snap("02-conditional-choice")
 if btn==null:quit(2);return
 btn.pressed.emit()
 var seen=false;var limit=Time.get_ticks_msec()+4500
 while Time.get_ticks_msec()<limit:
  await process_frame
  if reel.get_meta("ridge_witness_animating",false) and reel.material is ShaderMaterial:
   var progress=float(reel.material.get_shader_parameter("progress"))
   if progress>.25 and progress<.80:
    seen=true;ck(a.camera.zoom.x>normal_zoom.x*1.5,"motivated actual camera close shot shows material");await snap("03-material-seam-mid");break
 ck(seen,"actual scene unfolds through physical material seam, not a pop")
 ck(s.g.deadAirChapter.phase=="verified" and s.g.observations.has("ridge-material-witness"),"actual native verified phase admits earned physical witness")
 while reel.get_meta("ridge_witness_animating",false):await process_frame
 ck(reel.texture!=orig and reel.scale==scale_before and reel.position==at and not reel.material is ShaderMaterial,"substituted art remains on original anchor, shader retired")
 ck(s.map_data()==m,"native map grid and collision unchanged")
 ck(reel.get_meta("ridge_material_state","")=="divergent" and a.world.get_node_or_null("FloorDetails/RidgeCableMineralSeam")!=null,"actual persistent ground and solid prop")
 # Capture material after state settles before conversation overlays.
 await snap("04-reel-settled")
 await create_timer(.85).timeout
 ck(a.camera.zoom.is_equal_approx(normal_zoom),"normal player camera restored after close shot")
 ck(not s.institutional_record("ridge-material-witness").is_empty(),"earned actual case file")
 a.cancel_cast_intro();a.close_panel();await process_frame
 ck(s.save_case("user://ridge-after.json"),"earned native case saved")
 a.queue_free();await process_frame;await process_frame
 var reload=S.new();ck(reload.load_case("user://ridge-after.json"),"earned after state reopens")
 a=await app_from(reload)
 reel=a.world.get_node_or_null("Objects/Obstacle_13") as Sprite2D
 ck(reel!=null and reel.get_meta("ridge_material_state","")=="divergent" and not reel.get_meta("ridge_witness_animating",false),"persistent reload without replaying graphic")
 a.camera.position=a.field_camera_target(reel.position);await snap("05-after-reload")
 ck(reload.g.deadAirChapter.phase=="verified" and reload.institutional_record("ridge-material-witness").id=="ridge-material-witness","same native case remains available")
 a.queue_free();await process_frame;await process_frame
 var quiet=S.new();ck(quiet.load_case("user://ridge-witness-before.json"),"original earned checkpoint may replay under reduced-motion setting")
 a=await app_from(quiet);a.reduced_scene_motion=true
 var quiet_zoom=a.camera.zoom;reel=a.world.get_node_or_null("Objects/Obstacle_13") as Sprite2D
 a.interact_world("chapter2-compare");await process_frame
 var reduced_btn=a.layer.get_node_or_null("Chapter2Action_conditional") as Button
 if reduced_btn:reduced_btn.pressed.emit()
 await process_frame
 ck(quiet.g.deadAirChapter.phase=="verified" and reel.get_meta("ridge_material_state","")=="divergent","reduced-motion instant native alternate presentation")
 ck(not reel.get_meta("ridge_witness_animating",false) and a.camera.zoom==quiet_zoom,"no camera zoom or material warp with reduced motion")
 a.queue_free();await process_frame
 print("RIDGE MATERIAL RENDER ",n," checks ",fail," failures")
 quit(0 if fail==0 else 1)
