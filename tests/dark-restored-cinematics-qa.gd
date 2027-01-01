extends SceneTree
const S=preload("res://scripts/State.gd")
var count=0;var fail=0
func ck(v:bool,m:String):
 count+=1
 if v:print("PASS ",m)
 else:fail+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func run():
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/kinesis-chapters.json"))
 var entry=manifest.clips.dark;var loop=manifest.clips["dark-fold"]
 ck(entry.path!=loop.path and entry.sha256!=loop.sha256,"Dark Place entry and returning-block loop genuinely distinct films")
 ck(entry.duration==5.64 and loop.duration==4.24,"preserved entry and shorter returning-loop timing")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var initial=app.state.g.duplicate(true)
 for k in ["dark","dark-fold"]:
  var r=manifest.clips[k];var path="res://"+str(r.path)
  ck(not r.get("scored",false),"regional audio remains authoritative "+k)
  ck(ResourceLoader.exists(path) and FileAccess.get_sha256(path)==r.sha256,"exact manifest asset "+k)
  var stream=load(path) as VideoStream
  ck(stream!=null,"native video resource "+k)
  var v=VideoStreamPlayer.new();v.stream=stream;v.volume_db=-80;root.add_child(v);v.play()
  await create_timer(.65).timeout
  ck(v.is_playing() and v.stream_position>.1,"actual Godot decode advances "+k)
  v.paused=true;var paused=v.stream_position;await create_timer(.15).timeout
  ck(absf(v.stream_position-paused)<.1,"pause preserves playhead "+k)
  v.paused=false;await create_timer(.15).timeout
  ck(v.stream_position>paused,"playback resumes "+k)
  v.stop();v.queue_free();await process_frame
  ck(not app.start_story_film(k,func():pass),"headless fallback without alternate state "+k)
  ck(app.state.g==initial,"presentation cannot mutate save "+k)
 var s=app.state
 ck(s.load_case("user://092-before-dark-loop.json"),"genuinely earned pre-loop save")
 ck(s.g.map=="dark_street" and int(s.g.liminalChapter.loop)==0,"loop pending in native map")
 ck(s.liminal_chapter_details().title=="EPISODE ZERO / THE LAST DEPARTURE","native prologue title is no longer confused with later Chapter III")
 var door=s.map_data().doors.filter(func(d):return d.to=="dark_station")[0]
 var route=s.route(Vector2i(door.x,door.y))
 ck(not route.is_empty(),"actual first loop doorway reachable")
 for step in route.steps:s.step(step.x,step.y)
 ck(s.g.map=="dark_street" and s.g.liminalChapter.loop==1,"native first loop returns to Last Street")
 ck(s.save_case("user://168-loop-earned.json") and s.load_case("user://168-loop-earned.json") and s.g.liminalChapter.loop==1,"committed loop persists on reload")
 print("DARK RESTORED FILMS ",count-fail,"/",count)
 quit(int(fail>0))
