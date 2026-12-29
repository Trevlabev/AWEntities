extends SceneTree
var checks=0
func ck(v:bool,msg:String):
 checks+=1
 if not v:push_error(msg);quit(1);assert(v,msg)
 print("PASS ",msg)
func _initialize():call_deferred("run")
func run():
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-chapters.json"))
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var state_before=app.state.g.duplicate(true)
 var expected={"hybrid_opening":60.0,"hybrid_return":60.0,"hybrid_whisplet":24.0,"hybrid_motif":24.0,"hybrid_facet":24.0}
 for key in expected:
  var row=data.clips[key];var path="res://"+row.path
  ck(ResourceLoader.exists(path),key+" runtime asset exists")
  var source=load(path) as VideoStream
  ck(source!=null,key+" Godot native video resource")
  var video=VideoStreamPlayer.new();video.stream=source;video.volume_db=-80.0;root.add_child(video);video.play()
  await create_timer(.8).timeout
  ck(video.is_playing() and video.stream_position>0.0,key+" decodes and advances")
  video.paused=true;var paused=video.stream_position;await create_timer(.15).timeout
  ck(absf(video.stream_position-paused)<.08,key+" focus pause")
  video.paused=false;await create_timer(.15).timeout
  ck(video.stream_position>paused,key+" resumes")
  video.stop();video.queue_free();await process_frame
  ck(not app.start_story_film(key,func():pass),key+" headless uses native fallback")
  ck(app.state.g==state_before,key+" no state mutation")
 app.reduced_scene_motion=true
 ck(not app.start_story_film("hybrid_opening",func():pass),"reduced motion skips film")
 app.queue_free()
 print("CINEMATIC ASSET CHECKS ",checks);quit()
