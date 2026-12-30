extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var id="research-packet-road-fam-013"
 var s=State.new();ck(s.load_case(OS.get_environment("FOLIO_ROAD")) and s.g.map=="road" and s.nearby(id),"actual earned field record beside Staticub dossier")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.state=s;m.start_case();m.set_process(false);await process_frame
 m.reduced_scene_motion=false
 var before=s.g.party.duplicate(true);var proof=s.g.research.duplicate(true)
 m.interact_world(id)
 ck(s.g.dossierRecovered.has("AWE-037") and s.g.party==before and s.g.research==proof,"actual recovery commits document without fabricating registration or growth")
 ck(m.world.get_node_or_null("RecoveredFolioVisual")!=null and m.modal,"physical earned object animates before opening the archive")
 await create_timer(.7).timeout
 ck(m.world.get_node_or_null("RecoveredFolioVisual")==null and m.world.get_node_or_null("Objects/Point_"+id)==null,"pickup presentation cleaned up and only committed packet disappears")
 ck(is_instance_valid(m.layer) and m.layer.name=="ResearchArchive","same archive opens after the brief recovery")
 ck(s.dossier_record("AWE-037").recovered and s.dossier_record("AWE-037").registered,"legitimate previously bound specimen declassifies")
 m.close_panel();var copy=State.new();ck(copy.load_case(State.SAVE_PATH) and copy.g.dossierRecovered.has("AWE-037"),"recovery persists through canonical save")
 var reduced=State.new();ck(reduced.load_case(OS.get_environment("FOLIO_ROAD")),"same before-recovery record for reduced motion")
 m.state=reduced;m.start_case();await process_frame;m.reduced_scene_motion=true
 m.interact_world(id);await process_frame
 ck(reduced.g.dossierRecovered.has("AWE-037") and is_instance_valid(m.layer) and m.layer.name=="ResearchArchive" and m.world.get_node_or_null("RecoveredFolioVisual")==null,"reduced-motion path opens directly without sacrificing recovery")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame
 print("FIELD EVIDENCE RECOVERY ",checks," checks / ",failures," failures");quit(1 if failures else 0)
