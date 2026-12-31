extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func face(app,row:Dictionary,beat:String,shot_name:String)->void:
 app.show_pages([row],func():pass);await process_frame
 var portrait=app.layer.find_child("ConversationPortrait",true,false) as TextureRect
 ck(portrait!=null and portrait.texture!=null and portrait.texture.resource_path=="res://assets/vitality/expressions/vale-"+beat+".webp",shot_name+" actual page uses "+beat)
 if DisplayServer.get_name()!="headless" and not OS.get_environment("EVIDENCE").is_empty():
  await create_timer(1.0).timeout
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+shot_name+".png")
func cue(app,key:String):
 var expected=load("res://assets/music/"+key+".ogg") as AudioStreamOggVorbis
 var actual=app.music.stream as AudioStreamOggVorbis
 ck(app.music_key==key and app.music.playing and actual!=null and expected!=null and actual.packet_sequence==expected.packet_sequence,"original supplied cue playing: "+key)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true;app.audio_suspended=false
 var s=S.new()
 ck(s.load_case("user://fabula-optional-lab.json"),"earned lab fixture")
 app.state=s;app.start_case();await process_frame
 var rows=s.lab_intro_pages()
 var before=s.g.duplicate(true)
 await face(app,rows[0],"delight","01-lab-delight")
 await face(app,rows[1],"speculation","02-lab-speculation")
 await face(app,rows[2],"delight","03-lab-pattern")
 await face(app,rows[3],"concern","04-lab-safety")
 ck(s.g==before,"lab presentation is read-only")
 ck(s.load_case("user://return-heart-exit.json") and s.return_from_heart().ok,"earned Astral return")
 app.start_case();await process_frame
 rows=s.vestigia_return_pages();before=s.g.duplicate(true)
 var i=0
 for row in rows:
  if row.get("role")=="vale" and row.has("vitalityBeat") and not row.has("crisis_sequence"):
   await face(app,row,str(row.vitalityBeat),"05-astral-"+str(i));i+=1
 ck(i>=3 and s.g==before,"Astral return expression continuity and no state mutation")
 ck(s.load_case("user://fabula-optional-complete.json") and S.EpisodeConclusion.ready(s),"earned June rescue and actual future record")
 app.start_case();await process_frame
 rows=S.EpisodeConclusion.pages(s)
 for row in rows:
  if row.get("role")=="vale":await face(app,row,"realization","06-future-record")
  if row.get("role")=="june":
   app.show_pages([row],func():pass);await process_frame
   cue(app,"leitmotif_june")
 var e=s.interference_postcredits("user://vale-performance-proof.json")
 ck(e.get("id")=="INT-10","authentic postcredits witness")
 for row in S.Interference.pages(s,e):
  if row.get("role")=="vale":await face(app,row,str(row.vitalityBeat),"07-crisis-"+str(row.vitalityBeat))
 ck(s.interference_acknowledge("INT-10","user://vale-performance-proof.json"),"crisis acknowledgement commits")
 var r=s.start_next_chapter("ordinary","user://vale-performance-proof.json")
 ck(r.ok,"actual continuation to Chapter One")
 if r.ok:
  for row in r.pages:
   if row.get("role")=="vale":
    await face(app,row,str(row.vitalityBeat),"08-ordinary-"+str(row.vitalityBeat))
    cue(app,"rv_hypothesis")
 app.queue_free();await process_frame
 print("VALE NARRATIVE PERFORMANCE ",checks-fails,"/",checks)
 quit(1 if fails else 0)
