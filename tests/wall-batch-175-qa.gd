extends SceneTree
var failures=0
var checks=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func frame():
 await process_frame
 await RenderingServer.frame_post_draw
func median_calls()->float:
 var values=[]
 for i in range(8):
  await frame();values.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
 values.sort();return values[4]
func run():
 var S=load("res://scripts/State.gd")
 var state=S.new()
 var W=load("res://scripts/WorldComposition.gd")
 var E=load("res://scripts/EnvironmentFinish.gd")
 var rows=[]
 for fixture in ["episode-zero-qualified-AWE-004","return-before-rupture","094-hall-unrevealed","directorate-first-exit"]:
  ck(state.load_case("user://"+fixture+".json"),"genuine authored map from earned "+fixture)
  var data=state.map_data()
  for z in [2,4]:
   var vp=SubViewport.new();vp.transparent_bg=true;vp.size=Vector2i(data.width*24*z,data.height*24*z);vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
   var w=W.new();w.area=data;w.region=state.g.map;w.theme_family=W.family(state.g.map);w.thresholds=data.doors;w.finish_border=E.styled_texture("motel-border" if w.theme_family=="motel" else "bureau-border");w.scale=Vector2.ONE*z;vp.add_child(w)
   var live=await median_calls()
   var img=vp.get_texture().get_image();img.save_png(OS.get_environment("QA_OUT")+"/"+state.g.map+"-"+str(z)+".png")
   w.hide();var hidden=await median_calls()
   var diff=live-hidden;rows.append({"map":state.g.map,"scale":z,"draw_calls":diff})
   ck(diff<=12.0,"static wall pass at most 12 calls: "+state.g.map+" / "+str(z)+" actual "+str(diff))
   vp.queue_free();await process_frame
 var f=FileAccess.open(OS.get_environment("QA_OUT")+"/metrics.json",FileAccess.WRITE);f.store_string(JSON.stringify(rows,"\t"));f.close()
 print("WALL BATCH ",checks-failures,"/",checks);quit(int(failures>0))
