extends SceneTree
var failures=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+msg)
 else:print("PASS "+msg)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://synthesis-"+name+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.reduced_scene_motion=false
 var original=m.state.g.duplicate(true)
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/synthesis/atmos/manifest.json"))
 for id in manifest.maps:
  m.state.visit(id);m.load_map();await process_frame
  var field=m.world.get_node_or_null("SynthesisLightfield")
  ck(field!=null and field.get_child_count()==2,"native lightfield "+id)
  if field:
   var sizes=manifest.maps[id].world_size
   ck(field.get_child(0).texture.get_size()*field.get_child(0).scale==Vector2(sizes[0],sizes[1]),"registered world extent "+id)
   field.set_reduced(true);ck(field.incidence.modulate.a==1.0,"motion reduction "+id)
  if id in ["reception","motel","thirteen","astral","dark_platform","interstice"]:await capture(id)
 m.state.g=original.duplicate(true);m.load_map()
 for role in ["vale","lena","occupant","rhea","mara","cal","inez","officer","june"]:
  m.show_pages([{"speaker":role,"role":role,"text":"Neutral presentation fixture."}],func():m.close_panel());await process_frame
  var face=m.layer.find_child("ConversationPortrait",true,false)
  ck(face!=null and face.texture is AtlasTexture,"animated neutral face "+role)
  if face and face.texture is AtlasTexture:
   var previous=face.texture.region
   await create_timer(.14).timeout
   ck(face.texture.region!=previous,"real portrait frame advances "+role)
  m.close_panel();await process_frame
 m.reduced_scene_motion=true
 m.show_pages([{"speaker":"Vale","role":"vale","text":"Neutral presentation fixture."}],func():m.close_panel());await process_frame
 ck(not(m.layer.find_child("ConversationPortrait",true,false).texture is AtlasTexture),"reduced motion restores still art")
 m.close_panel();m.reduced_scene_motion=false
 for role in ["vale","inez","cal","occupant"]:
  for expr in ["focused","concern","relieved"]:
   m.show_pages([{"speaker":role,"role":role,"text":"Explicit expression fixture.","expression":expr}],func():m.close_panel());await process_frame
   ck(str(m.layer.find_child("ConversationPortrait",true,false).get_meta("AuthoredPortraitSource","")).ends_with(role+"-"+expr+".webp"),"authored expression retained "+role+" "+expr)
   m.close_panel();await process_frame
 # Filed records exercise actual native gate and UI.
 m.state.g=original.duplicate(true);m.close_panel()
 var before=m.state.g.duplicate(true)
 m.inspect_case_evidence("register",func():m.close_panel())
 ck(before==m.state.g and not m.modal,"undiscovered evidence rejected")
 for id in m.synthesis_evidence_data.records:
  m.state.g.observations.append(id)
  m.inspect_case_evidence(id,func():m.close_panel());await process_frame
  var work=m.layer.get_node_or_null("EvidenceWorkbench")
  ck(work!=null and not work.visible,"native record with optional examination "+id)
  if work:
   before=m.state.g.duplicate(true);m.layer.get_node("EvidenceExamineToggle").pressed.emit();await process_frame
   var pic=work.get_node("WorkbenchIllustration")
   ck(pic.size==Vector2(176,176) and pic.get_rect().end.x<=190,"illustration fits within left column "+id)
   ck(work.visible and not m.layer.get_node("EvidenceArtwork").visible,"native examine switch "+id)
   for hotspot in work.find_children("Hotspot_*","Button",true,false):hotspot.pressed.emit()
   ck(before==m.state.g,"examination read only "+id)
   if id=="register":await capture("evidence")
   m.layer.get_node("EvidenceExamineToggle").pressed.emit();ck(not work.visible,"restores record "+id)
  m.close_panel();await process_frame
 # Both-order comparisons, using real discovery gates and the native EXAMINE control.
 for pair in m.synthesis_evidence_data.comparisons:
  for order in [[pair.a,pair.b],[pair.b,pair.a]]:
   m.state.g=original.duplicate(true)
   m.state.g.observations=[order[0]]
   m.inspect_case_evidence(order[0],func():m.close_panel());await process_frame
   var w=m.layer.get_node("EvidenceWorkbench")
   ck(w.choices.disabled and w.choices.item_count==1,"comparison concealed until known "+order[1])
   m.close_panel();await process_frame
   m.state.g.observations.append(order[1]);before=m.state.g.duplicate(true)
   m.inspect_case_evidence(order[0],func():m.close_panel());await process_frame
   w=m.layer.get_node("EvidenceWorkbench")
   m.layer.get_node("EvidenceExamineToggle").pressed.emit();await process_frame
   ck(not w.choices.disabled and w.choices.item_count==2,"both records unlock comparison "+order[0])
   w.choices.item_selected.emit(1);ck(w.detail.text==pair.note and m.state.g==before,"corroboration read only "+order[0])
   m.close_panel();await process_frame
 # Check committed native dialogue cue only on exact authored text and role.
 var exact="June vanished in yesterday’s Astral test. Her equipment shut down normally, but the chair she sat in was empty."
 m.show_pages([{"speaker":"Vale","role":"vale","text":exact}],func():m.close_panel());await process_frame
 ck(str(m.layer.find_child("ConversationPortrait",true,false).get_meta("AuthoredPortraitSource","")).ends_with("vale-focused.webp"),"exact line selects reviewed expression")
 m.close_panel();await process_frame
 m.show_pages([{"speaker":"Vale","role":"vale","text":exact+" Changed."}],func():m.close_panel());await process_frame
 ck(m.layer.find_child("ConversationPortrait",true,false).texture is AtlasTexture,"mismatched text does not inherit cue")
 m.close_panel();await process_frame
 for pair in [["AWE-010", "AWE-011", "", 8], ["AWE-011", "AWE-012", "art_reading", 13], ["AWE-013", "AWE-014", "", 8], ["AWE-014", "AWE-015", "colony_reading", 13], ["AWE-022", "AWE-023", "", 8], ["AWE-023", "AWE-024", "route_reading", 13], ["AWE-028", "AWE-029", "", 8], ["AWE-029", "AWE-030", "shadow_reading", 13], ["AWE-037", "AWE-038", "", 8], ["AWE-038", "AWE-039", "signal_reading", 13], ["AWE-061", "AWE-062", "return_call", 10], ["AWE-063", "AWE-064", "carrier_reading", 11], ["AWE-109", "AWE-110", "lens_reading", 10], ["AWE-016", "AWE-017", "", 8], ["AWE-017", "AWE-018", "", 14], ["AWE-085", "AWE-086", "light_reading", 10], ["AWE-093", "AWE-094", "", 11], ["AWE-101", "AWE-102", "intention_route", 12], ["AWE-083", "AWE-084", "inverse_flame_study", 12]]:
  m.state.g=original.duplicate(true)
  m.state.g.party=[m.state.owned_unit(pair[0],pair[3])]
  m.state.learn(pair[0],1,true)
  if pair[2]=="lens_reading":m.state.g.liminalChapter.lens=true
  elif pair[2]!="":
   var research=m.state.g.research[pair[0]]
   research.proof={"field_observation":true,"direct_ritual":true}
   if pair[2]=="inverse_flame_study":m.state.g.party[0].ics.discoveries=["inverse-flame-study"]
  var result=m.state.manifest_partner(0,false)
  ck(result.ok and result.get("to","")==pair[1],"native eligible transition "+pair[0])
  if not result.ok:continue
  before=m.state.g.duplicate(true)
  m.show_manifestation(result,0,false);await process_frame
  var morph=m.layer.get_node_or_null("AnatomicalMorph")
  ck(morph!=null and morph.texture is AtlasTexture,"native atlas "+pair[0])
  if pair[0]=="AWE-010":await create_timer(1.25).timeout;await capture("manifestation")
  var skip=m.layer.get_children().filter(func(n):return n is Button and n.text=="SKIP REVEAL")[0]
  skip.pressed.emit();await process_frame
  ck(m.state.g==before and m.state.g.party[0].id==pair[1],"skip does not duplicate result "+pair[0])
  m.close_panel();await process_frame
 m.queue_free();await process_frame;print("SYNTHESIS NATIVE UI ",checks," checks / ",failures," failures");quit(1 if failures else 0)
