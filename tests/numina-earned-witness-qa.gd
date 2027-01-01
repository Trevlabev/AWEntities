extends SceneTree
var failed=0
var checks=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failed+=1;push_error(msg)
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 var im=root.get_texture().get_image()
 if im!=null and not im.is_empty():im.save_png("user://numina-"+name+".png")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://04-New-containment-warning-pending.json"),"authentic reached Operations warning fixture loads")
 if app.state.g.interference.pending!=["INT-13"]:
  ck(false,"authentic pending witness");app.queue_free();quit(1);return
 app.reduced_scene_motion=false
 app.start_case();await process_frame;await process_frame
 if app.interference_active_id.is_empty():app.begin_interference(app.state.Interference.by_id("INT-13"),false)
 await process_frame
 ck(app.interference_active_id=="INT-13" and app.modal,"native pending witness resumes")
 var saw_soren=0
 var saw_choral=false
 var saw_original=false
 for n in range(25):
  if not app.modal or not app.state.g.interference.pending.has("INT-13"):break
  if app.layer.name=="CrisisWitness":
   var seq=app.layer.get_node("CosmologicalCrisisSequence")
   if seq.stage=="choral_trace":
    saw_choral=true
    ck(seq.retained_film!=null and seq.retained_film.is_playing(),"actual authored 3D-derived clip playing")
    await create_timer(.85).timeout
    await capture("earned-choral-motion")
   if seq.stage=="relay_return":saw_original=true
   seq.finish_now();await process_frame
  else:
   var title=app.layer.find_children("*","Label",true,false).filter(func(l):return l.text.begins_with("DR. SOREN"))
   if not title.is_empty():
    saw_soren+=1
    ck(app.layer.find_child("ConversationPortrait",true,false)!=null,"earned Soren page has authored portrait")
    if saw_soren==1:
     if is_instance_valid(app.dialogue_text):app.dialogue_text.visible_ratio=1.0
     await capture("earned-soren")
  app.advance_page();await process_frame;await process_frame
 ck(saw_soren==3 and saw_choral and saw_original,"all native authored pages reached, original preserved")
 ck(app.state.g.interference.pending.is_empty() and app.state.g.interference.committed.has("INT-13"),"native actual acknowledgement persisted")
 var reopened=app.state.get_script().new()
 ck(reopened.load_case() and reopened.g.interference.pending.is_empty() and reopened.g.interference.committed.has("INT-13"),"completed scene reloads without repeat")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("NUMINA EARNED ",checks," checks / ",failed," failed")
 quit(int(failed>0))
