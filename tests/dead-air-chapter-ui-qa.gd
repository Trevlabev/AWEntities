extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://chapter2-ridge-arrival.json"),"earned chapter arrival")
 app.start_case();await process_frame
 ck(app.world.name=="Map_broadcast_ridge" and app.world.get_node_or_null("OutdoorTerrain")!=null,"authored ridge scene and terrain")
 ck(app.world.get_node_or_null("Objects/Point_chapter2-lena")!=null,"canonical Lena actor")
 ck(go(app.state,"chapter2-lena"),"walk to Lena")
 app.interact_world("chapter2-lena");await process_frame
 ck(app.layer.get_node_or_null("Chapter2Action_consent")!=null,"live consent decision")
 if app.layer.get_node_or_null("Chapter2Action_consent"):
  app.layer.get_node("Chapter2Action_consent").pressed.emit();await process_frame
  ck(app.state.g.deadAirChapter.consent and app.layer.name=="BureauSpeakerDialogue","authored contextual dialogue")
 app.close_panel();await process_frame
 ck(app.state.load_case("user://chapter2-station-arrival.json"),"earned station entry")
 app.start_case();await process_frame
 ck(app.world.name=="Map_broadcast_station","actual station loaded")
 for id in ["isolate","receiver","tone","custody"]:
  var s=app.world.get_node_or_null("Objects/Point_chapter2-"+id) as Sprite2D
  ck(s!=null and s.texture!=null and "broadcast-" in s.texture.resource_path,"authored prop "+id)
 ck(app.music_key=="rv_stations" and app.available_music.has("rv_stations"),"station music from original soundtrack")
 ck(go(app.state,"chapter2-isolate"),"walk to cutout")
 app.interact_world("chapter2-isolate");await process_frame
 ck(app.layer.get_node_or_null("Chapter2Action_isolate")!=null,"explicit isolation interaction")
 app.layer.get_node("Chapter2Action_isolate").pressed.emit();await process_frame
 app.close_panel();await process_frame
 ck(go(app.state,"chapter2-check"),"walk to isolated monitor")
 app.interact_world("chapter2-check");await process_frame
 ck(app.layer.get_node_or_null("Chapter2Action_check")!=null,"independent receiver interaction")
 app.layer.get_node("Chapter2Action_check").pressed.emit();await process_frame
 ck(app.state.g.deadAirChapter.phase=="manifested","actual committed manifestation")
 app.close_panel();await process_frame
 ck(app.world.get_node_or_null("Objects/BroadcastField")!=null,"diegetic live monitor trace")
 ck(app.world.get_node_or_null("Objects/BroadcastRadio")!=null,"positioned recording audio")
 ck(app.state.load_case("user://chapter2-refrain-ready.json"),"earned encounter fixture")
 app.start_case();await process_frame
 var actor=app.world.get_node_or_null("Objects/Point_chapter2-refrain")
 ck(actor!=null and actor.visible and actor.texture!=null,"visible Refrain native field manifestation")
 ck(go(app.state,"chapter2-refrain"),"walk to Refrain")
 app.interact_world("chapter2-refrain");await process_frame
 ck(app.layer.get_node_or_null("Chapter2Action_reconcile")!=null and app.layer.get_node_or_null("Chapter2Action_battle")!=null,"both legitimate encounter choices")
 app.layer.get_node("Chapter2Action_reconcile").pressed.emit();await process_frame
 ck(app.state.g.deadAirChapter.disposition=="reconciled","UI commits peaceful outcome")
 app.close_panel();await process_frame
 ck(go(app.state,"chapter2-custody"),"walk to custody terminal")
 app.interact_world("chapter2-custody");await process_frame
 ck(app.layer.get_node_or_null("Chapter2Action_anonymized")!=null and app.layer.get_node_or_null("Chapter2Action_sealed")!=null,"two coherent record custody choices")
 app.layer.get_node("Chapter2Action_anonymized").pressed.emit();await process_frame
 ck(app.state.g.deadAirChapter.phase=="closed","UI closure persistent")
 for sound in app.find_children("*","AudioStreamPlayer",true,false):sound.stop()
 app.queue_free();await process_frame
 print("DEAD AIR CHAPTER UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
