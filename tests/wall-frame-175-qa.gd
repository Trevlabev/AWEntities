extends SceneTree
func _initialize():call_deferred("run")
func pause(s:float):await create_timer(s).timeout
func sample(main,n:String,profile:String)->Dictionary:
 main.render_profile=profile;main.apply_render_profile()
 await pause(.6)
 var frames=[];var calls=[];var objects=[];var start=Time.get_ticks_usec()
 for i in range(60):
  await process_frame
  var now=Time.get_ticks_usec();frames.append(float(now-start)/1000);start=now
  calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME));objects.append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
 frames.sort();calls.sort();objects.sort()
 return {"fixture":n,"map":main.state.g.map,"profile":profile,"p50ms":frames[29],"p90ms":frames[53],"p95ms":frames[56],"draw_calls":calls[29],"objects":objects[29]}
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3);Engine.max_fps=0
 var rows=[]
 for n in ["episode-zero-qualified-AWE-004","return-before-rupture","094-hall-unrevealed","directorate-first-exit"]:
  if not main.state.load_case("user://"+n+".json"):push_error("missing earned fixture "+n);quit(1);return
  main.start_case();await pause(.7)
  for profile in ["Full","Balanced"]:
   var r=await sample(main,n,profile);rows.append(r);print(JSON.stringify(r))
 var f=FileAccess.open(OS.get_environment("QA_OUTPUT"),FileAccess.WRITE);f.store_string(JSON.stringify(rows,"\t"));f.close();quit(0)
