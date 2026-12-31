extends SceneTree
const Cue=preload("res://scripts/CoherenceCue.gd")
const LocalLoop=preload("res://scripts/CoherenceLocalLoop.gd")
const Domain=preload("res://scripts/MemeticDomain.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func run():
 for key in ["memetic","patterned","astral","darkness","light","art","telekinetic","mold","threshold","temporal","altered","entropy","dream","paranatural","paradox","listener","choir","reply","woods","studio","archive","chamber","key","phone","clock","rain","fault","assembly","absence","concordance"]:
  var cue=Cue.new();ck(cue.configure(key,false),"transparent imported atlas "+key)
  cue.set_progress(.6);ck(cue.region_rect.position==Vector2(384,384),"native atlas advances "+key)
  cue.set_progress(1);ck(not cue.visible,"cue ends "+key);cue.free()
 for key in ["puddle","reverse_puddle","motel_neon","desk_dust","astral_stones","dark_seep","basin_current","relay_meter","twin_voices","tape_spindles","lamp_moths","station_glass"]:
  var loop=LocalLoop.new();ck(loop.configure(key,48,true),"local loop texture imported "+key)
  root.add_child(loop);await process_frame
  ck(not loop.is_processing(),"reduced motion holds local loop "+key);loop.queue_free()
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://152-workbench-chamber.json"),"earned chamber fixture")
 app.reduced_scene_motion=true;app.start_case();await process_frame
 app.render_profile="Balanced";app.apply_render_profile()
 var original=app.camera.zoom;var anchor=app.field_camera_target(app.player.position)
 app.render_profile="Performance";app.apply_render_profile();await process_frame
 ck(root.content_scale_size==Vector2i(720,432) and root.content_scale_mode==Window.CONTENT_SCALE_MODE_VIEWPORT,"Performance uses actual 720×432 render target")
 ck(app.screen.scale.is_equal_approx(Vector2(1.5,1.5)) and app.camera.zoom.is_equal_approx(original*.75),"screen and camera share scale")
 ck(anchor.is_equal_approx(app.field_camera_target(app.player.position)),"field camera world extent unchanged")
 app.load_map();await process_frame
 ck(app.camera.zoom.is_equal_approx(original*.75),"map reload preserves viewport ratio")
 var loops=app.world.get_node_or_null("CoherenceFieldLoops")
 ck(loops!=null and loops.spots.has("twin_voices") and not loops.spots.twin_voices.visible,"unaltered receiver shows no fake signal")
 var row=Domain.spec_for_map(app.state.g.map)
 var id=row.points[0]
 var success=false
 for p in app.state.field_points():
  if p.id==id:
   var route=app.state.route(Vector2i(p.x,p.y))
   for d in route.steps:app.state.step(d.x,d.y)
   success=app.state.nearby(id)
 ck(success,"native walk to receiver")
 app.load_map();await process_frame
 app.interact_world(id);await process_frame
 var tool=app.layer.get_node_or_null("MemeticWorkbench")
 ck(tool!=null,"pointer puzzle reachable at lower render resolution")
 if tool!=null:
  var src=tool.get_global_transform_with_canvas()
  ck(absf(src.x.length()-1.5)<.001,"actual control input transform matches display")
  # Complete the actual native instrument through its focus action.
  app.commit_alder_case(id,"memetic_isolate_receiver")
  await process_frame;await process_frame
  ck(app.state.g.observations.has("memetic_trial_chamber_0"),"native relation commits normally at lower resolution")
  loops=app.world.get_node_or_null("CoherenceFieldLoops")
  ck(loops!=null and loops.spots.twin_voices.visible,"actual independent receiver now animates")
 app.render_profile="Balanced";app.apply_render_profile()
 ck(root.content_scale_size==Vector2i(960,576) and app.camera.zoom.is_equal_approx(original),"reversible profile restores original render")
 print("COHERENCE WAVE 1 ",checks-fails,"/",checks);quit(int(fails>0))
