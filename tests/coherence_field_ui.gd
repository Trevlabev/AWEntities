extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(v:bool,msg:String):
 checks+=1
 if v:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func site(s,map_id,point)->bool:
 s.visit(map_id)
 for p in s.field_points():
  if p.id!=point:continue
  for d in [Vector2i(0,1),Vector2i(1,0),Vector2i(0,-1),Vector2i(-1,0)]:
   var pos=Vector2i(p.x,p.y)+d
   if s.valid_cell(pos,s.map_data()) and s.point_at(pos).is_empty() and s.door_at(pos).is_empty():
    s.g.x=pos.x;s.g.y=pos.y;s.g.dir="up" if d.y==1 else "down" if d.y==-1 else "left" if d.x==1 else "right";return true
 return false
func text_button(node:Node,term:String)->Button:
 for b in node.find_children("*","Button",true,false):
  if term in b.text:return b
 return null
func click(node:Node,term:String):
 var b=text_button(node,term);ck(is_instance_valid(b) and not b.disabled,"available control "+term)
 if is_instance_valid(b) and not b.disabled:b.pressed.emit()
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for capability in ["align","trace","sense","echo","isolate","fold"]:
  for active in [false,true]:
   var instrument=m.coherence_survey_instrument(capability,active)
   ck(instrument!=null and instrument.get_width()==384 and instrument.get_height()==384,"actual diagnostic asset "+capability+" / "+str(active))
 var s=State.new();ck(s.load_case("user://right-of-return-full.json"),"earned native prior campaign fixture")
 m.state=s;m.start_case();await process_frame
 ck(site(s,"reception","story-punchclock"),"clock interaction position");m.load_map();m.refresh_hud();await process_frame
 ck(m.coherence_button.visible and m.action_button.visible,"optional and ordinary controls both present")
 m.coherence_button.pressed.emit();await process_frame
 ck(m.layer.name=="CoherenceStudy","native study list")
 click(m.layer,"The unspent minute");await process_frame
 ck(m.layer.name=="FieldStudyPuzzle","real puzzle panel opened")
 var panel=m.layer.get_child(0);var file=panel.get_node("FileFinding")
 ck(file.disabled,"file disabled before solution")
 click(panel,"Yesterday");click(panel,"Tomorrow");click(panel,"Clock face");await process_frame
 ck(not file.disabled and panel.state.solved,"actual user controls solve puzzle")
 click(panel,"FILE FINDING");await process_frame
 ck(s.g.coherence.findings.has("coh-par-clock") and text_button(m.layer,"RETURN TO STUDIES")!=null,"saved finding visible")
 click(m.layer,"RETURN TO STUDIES");await process_frame
 ck(not m.modal,"finished study returns to field")
 ck(not m.coherence_button.visible and m.action_button.visible,"normal interaction remains after filing")
 ck(site(s,"orientation","briefing"),"near speaker for optional conversation");m.load_map();m.refresh_hud();await process_frame
 m.coherence_button.pressed.emit();await process_frame;click(m.layer,"The correction slip");await process_frame
 ck(m.layer.name=="OptionalConversation","optional actual speaker portrait")
 ck(text_button(m.layer,"Retain the original")!=null,"actual authored response choice")
 click(m.layer,"Retain the original");await process_frame
 ck(s.g.coherence.conversations.get("coh-c1",[])==["retain"] and m.layer.name=="BureauSpeakerDialogue","native dialogue result committed and expression page shown")
 m.close_panel();m.show_journal("observations");await process_frame
 ck(m.layer.find_child("coh-par-clock",true,false)!=null and m.layer.find_child("coh-c10",true,false)!=null,"journal displays recorded studies and conversations")
 m.close_panel();s.recover();ck(site(s,"road","story-quality-false-distance"),"actual road survey site");m.state.interact("story-quality-false-distance");m.load_map();m.refresh_hud();await process_frame
 m.coherence_button.pressed.emit();await process_frame;click(m.layer,"Survey the lost bearing");await process_frame
 ck(m.layer.find_child("SurveyInstrumentRest",true,false)!=null,"actual resting diagnostic sprite")
 click(m.layer,"Facet");await process_frame
 ck(m.layer.find_child("SurveyInstrumentActive",true,false)!=null,"actual active diagnostic sprite")
 ck(s.g.coherence.findings.has("coh-survey-01"),"actual conscious partner survey saved")
 m.close_panel();var u=s.owned_unit("AWE-004");s.g.reserve.append(u);s.learn(u.id,1,true)
 ck(s.project_to_interstice().ok,"project to actual reserve area");ck(site(s,"interstice","interstice-autonomous"),"near owned partner habitat");m.load_map();await process_frame
 m.show_interstice_specimen("autonomous",u.specimen_id);await process_frame
 click(m.layer,"SPEND TIME");await process_frame
 click(m.layer,"Present a sequence");await process_frame
 ck(s.g.coherence.relationships.get(u.specimen_id,{}).get("actions",[])==["pattern"],"individual relationship recorded through actual controls")
 ck(text_button(m.layer,"Present a sequence / OBSERVED")!=null,"observed relationship status uses readable ASCII text")
 ck(s.g.reserve[-1].ics.bond==0,"optional action independent from canonical bond")
 m.close_panel();m.queue_free();await process_frame
 print("COHERENCE FIELD UI ",checks," CHECKS ",fails," FAILURES");quit(0 if fails==0 else 1)
