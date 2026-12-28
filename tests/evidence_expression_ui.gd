extends SceneTree
var fails=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();var before=JSON.stringify(m.state.g)
 m.show_case_theory("00-13");await process_frame
 ck(m.layer.find_child("InspectEvidence_clerk",true,false)==null,"unfiled evidence has no inspectable image")
 m.inspect_case_evidence("clerk",func():pass)
 ck(m.layer.name=="CaseTheoryBoard" and before==JSON.stringify(m.state.g),"direct inspection cannot expose unearned records or mutate state")
 m.state.evidence("clerk");m.state.evidence("register");m.state.evidence("broadcast")
 m.show_case_theory("00-13");await process_frame
 for key in ["clerk","register","broadcast"]:
  var btn=m.layer.find_child("InspectEvidence_"+key,true,false)
  ck(btn!=null and btn.icon.resource_path.begins_with("res://assets/ui/evidence/"),key+" actual painted evidence")
  var old=JSON.stringify(m.state.g)
  if btn!=null:btn.pressed.emit();await process_frame
  ck(m.layer.name=="FiledEvidenceInspection","opens actual filed record "+key)
  var art=m.layer.find_child("EvidenceArtwork",true,false)
  ck(art!=null and art.texture.resource_path.ends_with(m.EVIDENCE_ART[key]+".png"),"inspection uses correct original illustration "+key)
  ck(m.layer.find_children("*","Label",true,false).any(func(x):return x.text==m.state.data.caseEvidence[key]),"inspection shows complete canonical text "+key)
  ck(old==JSON.stringify(m.state.g),"inspection does not change mechanics "+key)
  m.layer.find_children("*","Button",true,false).filter(func(x):return x.text=="BACK TO FILE")[0].pressed.emit();await process_frame
 m.close_panel();m.state.g.flags.orientation=true;m.state.g.observations=["story-punchclock","story-quality-misdirected-mail","call"];m.state.visit("orientation");m.state.g.x=10;m.state.g.y=5;m.load_map();m.show_orientation_debrief();await process_frame
 ck(m.layer.name=="AttendanceCase","attendance debrief available")
 if m.layer.name=="AttendanceCase":
  for i in range(3):
   var btn=m.layer.find_child("InspectAttendance_"+str(i),true,false)
   ck(btn!=null and btn.icon.resource_path.begins_with("res://assets/ui/evidence/"),"attendance illustrated record "+str(i))
   if btn!=null:
    btn.pressed.emit();await process_frame
    ck(m.layer.name=="FiledEvidenceInspection","attendance inspection opens")
    m.layer.find_children("*","Button",true,false).filter(func(x):return x.text=="BACK TO FILE")[0].pressed.emit();await process_frame
 m.close_panel();m.show_kit();await process_frame
 for key in ["supply-salve","supply-cell","supply-buffer"]:
  ck(m.layer.find_children("*","TextureRect",true,false).any(func(x):return x.texture!=null and x.texture.resource_path.ends_with("evidence/"+key+".png")),"actual field kit uses "+key)
 m.close_panel()
 for role in ["rhea","mara","june"]:
  for mood in ["concern","relieved","focused"]:
   var face=m.speaker_portrait(role,mood)
   ck(face!=null and face.resource_path.ends_with(role+"-"+mood+".webp"),"explicit portrait mood "+role+"/"+mood)
 m.show_pages([{"speaker":"AGENT RHEA","role":"rhea","pose":"concern","expression":"focused","text":"A recorded presentation fixture."}],func():m.close_panel());await process_frame
 ck(m.layer.find_child("ConversationPortrait",true,false).texture.resource_path.ends_with("rhea-focused.webp"),"actual authored dialogue renders expression")
 m.queue_free();await process_frame;quit(1 if fails else 0)
