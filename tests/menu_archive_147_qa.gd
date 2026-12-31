extends SceneTree
var fails=0
var checks=0
func _initialize():call_deferred("run")
func ck(condition:bool,message:String):
 checks+=1
 if condition:print("PASS ",message)
 else:fails+=1;push_error(message)
func txt(m)->Array:return m.layer.find_children("*","Label",true,false).map(func(n):return n.text)
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.start_case();m.state.choose("AWE-004")
 for id in ["AWE-001","AWE-007","AWE-010","AWE-013","AWE-028"]:
  m.state.g.party.append(m.state.owned_unit(id))
 m.show_menu();await process_frame
 ck(m.layer.find_child("TerminalResearchArchive",true,false)!=null,"Direct research navigation")
 m.show_party();await process_frame
 for i in range(6):ck(m.layer.find_child("PartyDetails_"+str(i),true,false)!=null,"Active slot "+str(i+1)+" visible")
 var identity=m.state.g.party[5].specimen_id
 m.layer.find_child("PartyDetails_5",true,false).pressed.emit();await process_frame
 ck(m.layer.name=="PartnerProfile" and txt(m).any(func(n):return str(identity) in n),"Last slot opens native profile by stable specimen ID")
 ck(m.layer.find_children("*","Button",true,false).any(func(n):return "PP" in n.text),"Technique library actionable in profile")
 m.show_party();await process_frame
 m.layer.find_child("PartySetLead_5",true,false).pressed.emit();await process_frame
 ck(m.state.g.party[0].specimen_id==identity,"Native lead action reorders exact individual")
 m.state.g.dossierRecovered=["AWE-004","AWE-002"]
 m.show_research_archive("recovered","","AWE-002");await process_frame
 ck(m.layer.find_child("ArchiveIndex_AWE-002",true,false)!=null,"Recovered file indexed")
 ck(txt(m).any(func(n):return "Registration required for declassification." in n),"Unregistered report redacted")
 var prior=m.state.g.duplicate(true)
 m.layer.find_child("ArchiveReadFull",true,false).pressed.emit();await process_frame
 ck(m.layer.name=="ResearchArchiveReader" and m.layer.find_child("SpecimenDocumentScroll",true,false).size.x>400,"Full reader has wider paper")
 ck(txt(m).any(func(n):return "Registration required for declassification." in n),"Expanded view preserves redactions")
 ck(m.layer.find_child("RegisteredSpecimenIllustration",true,false)==null,"Expanded view preserves withheld illustration")
 m.layer.find_child("ArchiveStudyTab",true,false).pressed.emit();await process_frame;await process_frame
 ck(txt(m).any(func(n):return "RESEARCH LOG RESTRICTED" in n),"Study tab preserves redaction")
 m.layer.find_child("ArchiveReaderReturn",true,false).pressed.emit();await process_frame
 ck(m.layer.name=="ResearchArchive" and txt(m).any(func(n):return "RESTRICTED" in n),"Return maintains chosen record")
 ck(m.state.g==prior,"Document examination is strictly presentational")
 m.show_research_archive("recovered","","AWE-004");await process_frame
 ck(m.layer.find_child("RegisteredSpecimenIllustration",true,false)!=null,"Original canonical artwork available after registration")
 m.layer.find_child("ArchiveReadFull",true,false).pressed.emit();await process_frame
 ck(m.layer.find_child("RegisteredSpecimenIllustration",true,false)!=null,"Full reader uses actual canonical artwork")
 print("MENU ARCHIVE QA ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
