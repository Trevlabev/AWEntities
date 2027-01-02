extends SceneTree
const State=preload("res://scripts/State.gd")
const Field=preload("res://scripts/MeridianEscalationField.gd")
var n=0
var f=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 n+=1
 if ok:print("PASS ",msg)
 else:f+=1;printerr("FAIL ",msg)
func snap(name):
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("AWE_QA_OUT")+"/"+name+".png")
func make_app(s,reduced=false):
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=reduced;app.start_case();app.cancel_cast_intro();await process_frame
 return app
func run():
 var s=State.new();ck(s.load_case("user://switchback-before-consent.json"),"genuine pre-consent arrival")
 var a=await make_app(s)
 var cabin=Field.cabin(a.world)
 ck(cabin!=null and cabin.texture.get_size()==Vector2(256,252),"actual cabin rendered by existing map")
 if cabin==null:quit(2);return
 var p=cabin.position;var sc=cabin.scale;var pos=s.position();var prior_zoom=a.camera.zoom
 var original=cabin.texture
 await snap("01-village-before")
 a.interact_world("chapter2-relay-lena");await process_frame
 var button=a.layer.find_child("Chapter2Action_relay_consent",true,false)
 ck(button!=null and not button.disabled,"native consent option in existing field UI")
 if button==null:quit(2);return
 await snap("02-consent")
 button.pressed.emit()
 var found=false;var midpoint=false;var pending_seen=false;var settled_close=false
 var cutoff=Time.get_ticks_msec()+15000
 while Time.get_ticks_msec()<cutoff:
  await process_frame
  if cabin.get_meta("meridian_cabin_pending",false):
   if not pending_seen and a.camera.zoom.x>prior_zoom.x*1.7:
    pending_seen=true
    ck(cabin.texture==original,"intact cabin stays visible until the camera arrives")
    await snap("03-original-close")
  if cabin.get_meta("meridian_cabin_animating",false) and cabin.material is ShaderMaterial:
   found=true
   var t=float(cabin.material.get_shader_parameter("progress"))
   if t>.15 and t<.90 and not midpoint:
    midpoint=true;await snap("04-cabin-transforming")
  if found and not cabin.get_meta("meridian_cabin_animating",false) and a.camera.zoom.x>prior_zoom.x*1.6 and not settled_close:
   settled_close=true;await snap("05-substituted-close")
  if found and not cabin.get_meta("meridian_cabin_animating",false) and not a.busy:break
 ck(found and midpoint and pending_seen and settled_close,"actual original, evolving and settled cinematic beats")
 ck(s.g.observations.has(Field.RECORD),"witness receipt committed through real menu")
 ck(cabin.get_meta("meridian_cabin_state","")=="substituted" and cabin.texture!=original and cabin.material==cabin.get_meta("meridian_cabin_material"),"settled replacement actual texture and no persistent shader")
 ck(cabin.position==p and cabin.scale==sc and s.position()==pos and a.camera.zoom==prior_zoom,"camera, existing sprite position, scale and player position restored")
 ck(a.world.get_node_or_null("FloorDetails/MeridianCabinWetStep")!=null,"physical localized aftermath remains")
 if is_instance_valid(a.cast_intro_layer):
  await create_timer(.6).timeout
  var cont=a.cast_intro_layer.get_node_or_null("ContinueCastIntro")
  if cont:cont.pressed.emit()
  await create_timer(.45).timeout
 await snap("06-cabin-aftermath-dialogue")
 a.queue_free();await process_frame;await process_frame
 var loaded=State.new()
 ck(loaded.load_case() and loaded.g.observations.has(Field.RECORD),"actual witnessed save reload")
 a=await make_app(loaded,true)
 cabin=Field.cabin(a.world)
 ck(cabin!=null and cabin.get_meta("meridian_cabin_state","")=="substituted" and not cabin.get_meta("meridian_cabin_animating",false),"reload/reduced motion stable altered cabin")
 # Independent gauge still exists as actual field point, not consumed by visual.
 ck(loaded.point_available("chapter2-relay-rain_gauge") and loaded.g.deadAirChapter.relay.records.is_empty(),"actual independent gauge remains available")
 await snap("07-reload-aftermath")
 a.queue_free();await process_frame
 print("SWITCHBACK VISUAL ",n," checks ",f," failures")
 quit(0 if f==0 else 1)
