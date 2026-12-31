extends SceneTree
const State=preload("res://scripts/State.gd")
const Perf=preload("res://scripts/FieldPerformance.gd")
var count=0
var failure=0
func _initialize():call_deferred("run")
func ck(value:bool,msg:String):
 count+=1
 if value:print("PASS ",msg)
 else:failure+=1;push_error(msg)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://fabula-optional-lab.json"),"earned lab fixture loads")
 app.start_case();app.reduced_scene_motion=false;app.audio_suspended=false
 if app.modal:app.close_panel()
 await process_frame;await process_frame
 ck(app.state.g.map=="lab","native lab shown")
 var visible=0
 var expected=0
 for n in app.field_specimens:
  var id=str(n.get_meta("specimen"))
  var admitted=not bool(app.state.g.research.get(id,{}).get("bound",false)) and not app.colleague_pod_claimed(id)
  if admitted:expected+=1
  ck(n.visible==admitted,"canonical pod visibility "+id)
  if not n.visible:continue
  visible+=1
  var overlay=n.get_node_or_null("FieldPerformance")
  ck(overlay!=null and overlay.visible and overlay.texture!=null,"unbound pod displays atlas "+str(n.get_meta("specimen")))
 ck(visible==expected,"bound and colleague-claimed pods remain hidden")
 ck(app.partner.get_node_or_null("FieldPerformance")!=null and app.partner.self_modulate.a==0.0,"native partner uses original canonical performance")
 var prior=app.partner.position
 app.partner_action();await process_frame
 ck(app.partner.get_meta("performance_cue",{}).get("clip")=="recognize","actual optional check-in cues recognition")
 ck(app.partner.position==prior,"animation cannot change actor root")
 app.reduced_scene_motion=true;await process_frame
 ck(app.partner.self_modulate.a==1.0,"reduced motion restores native appearance")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("ETHOLOGY UI ",count," checks / ",failure," failures");quit(1 if failure else 0)
