extends SceneTree
const State=preload("res://scripts/State.gd")
var passed=0
var failed=0
func ck(ok:bool,label:String):
 if ok:passed+=1;print("PASS ",label)
 else:failed+=1;printerr("FAIL ",label)
func go(s:State,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return true
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=app.state
 ck(s.load_case("user://episode-zero-post.json"),"earned pre-finale record")
 app.start_case();await process_frame
 ck(go(s,Vector2i(4,5)),"walk to real return entry")
 app.interact_world("story-caseboard");await process_frame
 ck(app.layer.name=="EpisodeReturnRecord","future record remains cinematic")
 app.show_episode_pages();await process_frame
 app.play_episode_coda();await process_frame
 ck(app.layer.name=="EpisodeZeroConclusion","credits completion reaches dedicated continue screen")
 ck(not s.g.interference.committed.has("INT-10"),"no crisis before explicit continuation")
 var begin=app.layer.find_child("ContinueAfterEpisode",true,false)
 ck(begin!=null and begin.text=="CONTINUE THE STORY","explicit story continuation")
 if begin!=null:begin.pressed.emit();await process_frame
 ck(s.g.interference.committed.has("INT-10"),"real post-credit reality bleed committed")
 ck(app.world.get_node_or_null("FloorDetails/Interference_floor_INT-10")!=null,"persistent mixed realm surface in Operations")
 ck(app.world.get_node_or_null("Objects/Interference_relief_INT-10")!=null,"visible physical incursion")
 ck(str(app.layer.name).begins_with("BureauSpeakerDialogue"),"character-led witnessed event")
 app.finish_interference(State.Interference.by_id("INT-10"));await process_frame
 ck(s.g.ordinaryHours.phase=="collecting","native story now underway")
 ck(str(app.layer.name).begins_with("BureauSpeakerDialogue"),"new character scene, not a board")
 ck(s.save_case("user://browser-ordinary-start.json"),"real continuation fixture")
 app.close_panel()
 ck(s.load_case("user://alder-guardian-earned.json"),"actual Alder earned record")
 app.start_case();await process_frame
 for d in s.map_data().doors:
  if d.to=="alder_town":ck(go(s,Vector2i(d.x,d.y)) and s.g.map=="alder_town","walk native orchard exit");break
 app.load_map();await process_frame
 var current=app.world.get_node_or_null("Objects/Point_alder-current-address")
 var old=app.world.get_node_or_null("Objects/Point_alder-old-address")
 var receipt=app.world.get_node_or_null("Objects/Point_alder-receipt")
 var elsie=app.world.get_node_or_null("Objects/Point_alder-resident")
 ck(current!=null and current.texture.resource_path.contains("alder-address-mailbox"),"current address is not a second kettle")
 ck(old!=null and old.texture.resource_path.contains("alder-kettle-step"),"one real kettle on doorstep")
 ck(receipt!=null and receipt.texture.resource_path.contains("alder-receipt-crate"),"receipt lies on crate")
 ck(old.texture.get_width()*old.scale.x<=30.1 and receipt.texture.get_width()*receipt.scale.x<=22.1,"ground props sized correctly")
 ck(elsie.texture.get_height()*elsie.scale.y<=34.1,"character scale matches recruit")
 ck(app.speaker_portrait("elsie").resource_path.contains("/elsie.webp") and app.speaker_portrait("theo").resource_path.contains("/theo.webp"),"canonical illustrated portraits")
 ck(s.save_case("user://browser-alder-style.json"),"real Alder visual fixture")
 ck(s.load_case("user://relay06-qa.json"),"real relay encounter fixture")
 app.start_case();await process_frame
 ck(app.world.name=="Map_relay_gorge","rendered relay map")
 app.queue_free();await process_frame
 print("CONTINUATION / STYLE UI ",passed," passed / ",failed," failed")
 quit(int(failed>0))
