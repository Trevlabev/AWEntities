extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 if im!=null and not im.is_empty():im.save_png("user://numina-"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://episode-zero-qualified-AWE-004.json"),"authentic Episode Zero save loaded")
 if not app.state.next_chapter_available("ordinary"):ck(false,"credits continuation available");quit(1);return
 app.reduced_scene_motion=false;app.start_case();await process_frame
 app.begin_postcredits();await process_frame
 ck(app.state.g.interference.pending==["INT-10"],"actual postcredits commits native crisis")
 if app.layer.name=="InterferenceManifestation":
  var buttons=app.layer.find_children("*","Button",true,false).filter(func(b):return b.text=="SKIP")
  if not buttons.is_empty():buttons[0].pressed.emit();await process_frame
 var saw_alignment=false
 var saw_hint=false
 for n in range(35):
  if not app.modal or not app.state.g.interference.pending.has("INT-10"):break
  if app.layer.name=="CrisisWitness":
   var seq=app.layer.get_node("CosmologicalCrisisSequence")
   if seq.stage=="primordial_hint":saw_hint=true
   if seq.stage=="archival_alignment":
    saw_alignment=true
    ck(app.music_context=="wv6_architecture_existence" and app.music_key=="wv6_architecture_existence" and app.music.stream is AudioStreamOggVorbis and not app.music.stream.loop,"new original Wave VI recording actually requested and playing as finite cue")
    ck(app.music.playing,"native Wave VI playback active")
    var until=Time.get_ticks_msec()+10000
    while seq.phase<.50 and Time.get_ticks_msec()<until:await process_frame
    await capture("actual-archival-transition")
    ck(seq.shader_material.get_shader_parameter("progress")>=.50,"actual architectural transition shader active")
    var film_until=Time.get_ticks_msec()+10000
    while seq.phase<.79 and Time.get_ticks_msec()<film_until:await process_frame
    ck(seq.registry_film!=null and seq.registry_film.is_playing(),"actual secondary articulated optical film playing")
    await capture("actual-registry-motion")
    seq.finish_now();await capture("actual-archival-settled")
   seq.finish_now()
  app.advance_page();await process_frame;await process_frame
 ck(saw_hint and saw_alignment,"original and new optical witness reached via native story")
 ck(app.state.g.interference.pending.is_empty() and app.state.g.interference.committed.has("INT-10"),"actual witness acknowledgement")
 ck(app.state.g.returnSpine.future and app.state.g.flags.darkReunited,"earned June and future return record preserved")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("NUMINA POSTCREDITS ",checks," checks / ",failures," failed")
 quit(int(failures>0))
