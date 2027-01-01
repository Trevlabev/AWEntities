extends SceneTree
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:failures+=1;printerr("FAIL ",why)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 ck(app.state.load_case("user://pocket-mid.json"),"actual midway protective ritual record restored")
 app.start_case();await process_frame;await process_frame
 # Explicitly exercise the retained direct-input accessibility path; the default physical mechanism has its own native tests.
 if not app.ritual_direct_controls:
  app.layer.get_node("RitualInputMode").pressed.emit();await process_frame
 ck(is_instance_valid(app.layer) and app.layer.name=="DirectExposure","actual Main restores active ritual UI")
 if not is_instance_valid(app.layer) or app.layer.name!="DirectExposure":quit(1);return
 var actor=app.layer.get_node_or_null("RitualEntity")
 ck(actor!=null and actor.texture!=null and actor.texture.get_width()>0,"canonical Pocket Absence art actually loaded")
 var visual=app.layer.get_node_or_null("ProtectedVacancyVisual")
 ck(visual!=null and visual.phenotype=="AWE-125" and visual.stable,"authored void visual reflects protection actually committed")
 var p=app.layer.get_node_or_null("RitualAction_shield");var anchor=app.layer.get_node_or_null("RitualAction_anchor")
 ck(p!=null and p.text=="PROTECT" and p.tooltip_text.contains("empty place"),"site-specific protective action caption and explanation")
 ck(anchor!=null and anchor.text=="HOLD SPACE","site-specific anchored empty place caption")
 var status=app.layer.get_node_or_null("VacancyStatus")
 ck(status!=null and status.text.contains("PROTECTED"),"visible protection status reflects actual relation")
 var before=app.state.g.duplicate(true)
 app.reduced_scene_motion=true;app.show_direct_exposure();await process_frame
 visual=app.layer.get_node_or_null("ProtectedVacancyVisual")
 if visual==null or visual.is_processing() or app.state.g!=before:
  print("Reduced diagnostic present=",visual!=null," processing=",visual.is_processing() if visual else false," state_changed_keys=",app.state.g.keys().filter(func(k):return before.get(k)!=app.state.g.get(k)))
 ck(visual!=null and not visual.is_processing() and app.state.g==before,"reduced motion preserves correct ritual, no state side effects")
 anchor=app.layer.get_node_or_null("RitualAction_anchor")
 if anchor==null:quit(1);return
 anchor.pressed.emit();await process_frame
 ck(app.state.direct_exposure_details().relations.has("anchor"),"actual button commits native anchor")
 var invite=app.layer.get_node_or_null("RitualAction_attune")
 ck(invite!=null and invite.text=="INVITE","invitation caption reflects voluntary binding")
 if invite==null:quit(1);return
 invite.pressed.emit();await process_frame
 ck(app.state.direct_exposure_details().relations.has("attune"),"actual invite button commits native relational fact")
 var seal=app.layer.get_node_or_null("RitualAction_seal")
 ck(seal!=null and seal.text=="ACCEPT","choice is consent rather than attack")
 if seal==null:quit(1);return
 seal.pressed.emit();await process_frame
 ck(not app.state.direct_exposure_active() and app.state.g.fieldPopulation.resolved.get("thirteen:wild125","")=="contained","actual finish establishes one native binding")
 ck(app.state.g.party.any(func(u):return u.id=="AWE-125"),"new entity in actual party")
 app.queue_free();await process_frame
 print("POCKET ABSENCE UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
