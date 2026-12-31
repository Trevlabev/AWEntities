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
 ck(app.state.load_case("user://fabula-optional-complete.json"),"earned early fixture")
 app.start_case();await process_frame
 ck(app.world.get_node_or_null("Objects/Point_alder-assignment")!=null,"Alder physical assignment folder")
 ck(go(app.state,"alder-assignment"),"reach assignment in actual map")
 app.interact_world("alder-assignment");await process_frame
 ck(app.layer.name=="AlderCase" and app.layer.get_node_or_null("AlderAction_accept")!=null,"live panel and actionable acceptance")
 app.layer.get_node("AlderAction_accept").pressed.emit();await process_frame
 ck(app.state.g.alderBasin.phase=="accepted" and app.layer.name=="BureauSpeakerDialogue","actual acceptance presents Mercer/Rhea scene")
 app.close_panel();await process_frame
 app.interact_world("alder-assignment");await process_frame
 ck(app.layer.get_node_or_null("AlderAction_depart")!=null,"physical regional travel accessible")
 app.layer.get_node("AlderAction_depart").pressed.emit();await process_frame
 ck(app.state.g.map=="alder_square" and app.shown_map=="alder_square" and app.world.name=="Map_alder_square","actual native village center scene instantiated")
 ck(app.world.get_node_or_null("OutdoorTerrain")!=null and app.world.get_node_or_null("Objects/Point_alder-square-theo")!=null,"painterly terrain and original Theo actor present")
 ck(app.available_music.has("alder_basin") and app.music_key=="alder_basin","regional original music selected")
 ck(app.music.stream is AudioStreamOggVorbis and app.music.stream.loop and app.music_loop_start>0 and app.music_loop_end>app.music_loop_start,"actual music director configured loop bounds")
 app.close_panel();await process_frame
 ck(app.current_field_objective().contains("dispatch maps"),"HUD directs to actual human investigation")
 ck(app.state.load_case("user://alder-witness-before.json"),"earned orchard witness fixture")
 app.start_case();await process_frame
 ck(app.shown_map=="alder_habitat","orchard scene actual save restored")
 ck(go(app.state,"alder-guardian"),"actual guardian point reachable")
 app.interact_world("alder-guardian");await process_frame
 ck(app.layer.get_node_or_null("AlderAction_observe")!=null,"actual observation button")
 app.layer.get_node("AlderAction_observe").pressed.emit();await process_frame
 ck(app.layer.name=="CrisisWitness" and app.layer.get_node_or_null("CosmologicalCrisisSequence/OrchardBoundaryPlate")!=null,"new cinematic actual authored scene")
 var seq=app.layer.get_node_or_null("CosmologicalCrisisSequence")
 ck(seq!=null and seq.boundary_origin.texture.resource_path.ends_with("alder-foundation.png") and seq.boundary_echo.texture.resource_path.ends_with("alder-foundation.png") and seq.get_node_or_null("FixedAddressMarker")!=null,"actual foundation and fixed address marker")
 if seq!=null:
  seq.set_phase(.6);ck(seq.boundary_echo.modulate.a>.1,"manifestation animation advances")
  seq.finish_now();ck(seq.finished,"skip and reduced-motion final state settles")
 app.close_panel();await process_frame
 app.show_journal();await process_frame
 ck(app.layer.find_child("AlderAssignment",true,false)!=null,"journal contains current regional assignment")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 print("ALDER BASIN UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
