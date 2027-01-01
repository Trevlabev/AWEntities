extends SceneTree
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:failures+=1;push_error(m)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case();await create_timer(.7).timeout
 app.show_soundtrack_player();await process_frame
 var p=app.soundtrack_menu
 ck(p.tracks.size()==88,"exact installed native music count")
 for i in range(p.tracks.size()):
  p.select_track(i);await create_timer(.12).timeout
  var source=ResourceLoader.load("res://assets/music/"+p.tracks[i].key+".ogg")
  ck(source is AudioStreamOggVorbis and p.transport.stream!=null and p.transport.stream.packet_sequence==source.packet_sequence and p.transport.stream.get_length()>0 and p.transport.playing and p.transport.get_playback_position()>0.0 and not p.transport.stream.loop,p.tracks[i].key+" actual decoded finite gameplay stream")
  source=null
 app.close_panel();await create_timer(.4).timeout
 ck(app.soundtrack_menu==null and not app.music.stream_paused,"preview closes and field restores")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await create_timer(1.0).timeout
 print("ACTUAL ORIGINAL RUNTIME TRACKS ",checks-failures,"/",checks);quit(int(failures>0))
