extends SceneTree
func _initialize():call_deferred("run")
func frame():
 await process_frame
 await RenderingServer.frame_post_draw
func measure()->float:
 var a=[]
 for i in range(4):
  await frame();a.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
 a.sort();return a[2]
func run():
 var S=load("res://scripts/State.gd");var state=S.new()
 if not state.load_case("user://episode-zero-qualified-AWE-004.json"):push_error("missing canonical case");quit(1);return
 var W=load("res://scripts/WorldComposition.gd");var E=load("res://scripts/EnvironmentFinish.gd")
 var names=state.data.maps.keys();names.sort();var rows=[]
 for id in names:
  if id.begins_with("astral") or id.begins_with("dark_") or id=="expedition" or id in ["road","clearing","listening_gorge","alder_town","alder_habitat","alder_square","alder_trail","broadcast_ridge","switchback_village","relay_approach","relay_woods","relay_studio","relay_archive","relay_chamber","relay_assembly","relay06_threshold","relay_interior","relay_gorge"]:continue
  var data=state.data.maps[id];var vp=SubViewport.new();vp.transparent_bg=true;vp.size=Vector2i(data.width*48,data.height*48);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
  var w=W.new();w.area=data;w.region=id;w.theme_family=W.family(id);w.thresholds=data.doors;w.finish_border=E.styled_texture("motel-border" if w.theme_family=="motel" else "bureau-border");w.scale=Vector2.ONE*2;vp.add_child(w)
  var visible=await measure();var img=vp.get_texture().get_image();img.save_png(OS.get_environment("QA_OUT")+"/"+id+".png")
  w.hide();var hidden=await measure()
  rows.append({"map":id,"size":[vp.size.x,vp.size.y],"draw_calls":visible-hidden});print(id," / ",visible-hidden)
  vp.queue_free();await process_frame
 var f=FileAccess.open(OS.get_environment("QA_OUT")+"/metrics.json",FileAccess.WRITE);f.store_string(JSON.stringify(rows,"\t"));f.close()
 print("ALL INTERIORS ",rows.size());quit(0)
