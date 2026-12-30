extends SceneTree
const State=preload("res://scripts/State.gd")
const Policy=preload("res://scripts/MusicPolicy.gd")
const I=preload("res://scripts/Interference.gd")
var checks=0;var failures=0
func _initialize():call_deferred("run")
func ck(result:bool,message:String):
 checks+=1
 if result:print("PASS ",message)
 else:failures+=1;push_error(message)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.reduced_scene_motion=true;app.audio_suspended=false
 ck(app.available_music.has("rv_uninvited") and app.available_music.has("rv_residual"),"new actual streams resolved")
 ck(app.state.load_case("user://fabula-optional-complete.json"),"real completed episode legacy case loads")
 app.start_case();await process_frame
 ck(app.music_key=="hq","unaffected Operations retains its established score")
 var event=I.by_id("INT-02")
 var route=app.state.route(I.center(event))
 for d in route.steps:
  await app.do_step(d)
  if app.modal:break
 ck(app.state.g.interference.pending==[event.id],"committed incident from walking route")
 ck(app.music_key=="rv_uninvited","Dark Place witness starts actual new finite score")
 ck(app.music.stream is AudioStreamOggVorbis and not app.music.stream.loop,"witness is a finite cue")
 var face=app.layer.get_node_or_null("ConversationPortrait")
 ck(face!=null and (face.texture.resource_path.contains("vitality/expressions/vale-delight") or face.texture.resource_path.contains("manifestation/expressions/vale-curious")),"canonical contextual Vale expression stays selected (MNF-08 or prior approved art)")
 ck(app.layer.find_child("SpeakerSprite",true,false)!=null,"animated speaker sprite remains available")
 ck(absf(app.music.volume_db-(app.music_volume_db-4.0))<.1,"dialogue cue duck")
 while app.modal and app.state.g.interference.pending.has(event.id):app.advance_page();await process_frame
 ck(app.state.g.interference.pending.is_empty(),"acknowledged by real native dialogue")
 ck(app.music_key=="rv_residual","settled area transitions to Residual Presence")
 ck(app.music.stream.loop and app.music_loop_start>0 and app.music_loop_end>app.music_loop_start,"residual uses measured real loop bounds")
 for i in range(3):
  app.music.seek(app.music_loop_end-.08);await create_timer(.25).timeout
  var pos=app.music.get_playback_position()
  ck(pos<app.music_loop_start+3.0 and app.music.playing,"actual loop seek across seam "+str(i+1)+" / "+str(pos))
 app.start_case();await process_frame
 ck(app.music_key=="rv_residual" and not app.modal,"legacy reload selects persistent music, does not replay incident")
 var old=app.music_key
 app.request_narrative_music("nonsense_missing")
 ck(app.music_key==old,"unsupported cue does not stop valid stream")
 app.set_music_volume(-14.0);ck(absf(app.music.volume_db+14)<.1,"music slider changes actual active stream")
 ck(Policy.resolve(true,"operations",{"interferenceResidue":true,"interferenceAudioAvailable":true},true,{"enemy":{"id":"AWE-010"},"kind":"wild","trainer":false})=="wild","battle takes priority over persistent incident")
 ck(Policy.resolve(true,"alder_habitat",{},true,{"enemy":{"id":"AWE-023"},"kind":"wild","trainer":false,"alder_guardian":true})=="rv_right_remain","committed guardian gets specific candidate, ordinary battle remains native")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("RESONANCE V NATIVE UI ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
