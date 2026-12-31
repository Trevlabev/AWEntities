extends SceneTree
const State=preload("res://scripts/State.gd")
const Archive=preload("res://scripts/SpecimenArchive.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func near(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func look(s,id:String)->Dictionary:
 if not near(s,id):ck(false,"reachable "+id);return {}
 return s.interact(id)
func door(s,to:String):
 for d in s.map_data().doors:
  if d.to!=to:continue
  var route=s.route(Vector2i(d.x,d.y))
  for step in route.steps:s.step(step.x,step.y)
  ck(s.g.map==to,"walk to "+to);return
 ck(false,"door "+to)
func lab(s):
 s.set_ecology_enabled(false);look(s,"register");ck(s.register_recruit("Marlow").ok,"actual intake")
 look(s,"story-punchclock");look(s,"story-quality-misdirected-mail");door(s,"orientation");ck(s.complete_elevator(),"elevator")
 look(s,"briefing");look(s,"call");ck(s.choose_orientation_response("ground").ok,"ground");look(s,"story-notice");look(s,"briefing")
 ck(s.resolve_orientation_debrief("witness").ok,"debrief");door(s,"lab");ck(s.complete_lab_intro(),"lab intro")
func run():
 var out=OS.get_environment("OUT")
 var s=State.new()
 ck(s.dossier_definition.records.size()==151,"151 authored reports loaded")
 ck(s.dossier_definition.packets.size()==35 and Archive.packet_ids(s.dossier_definition).size()==64,"35 optional packets; 64 individual dossiers")
 ck(s.dossier_counts()=={"recovered":0,"total":64,"declassified":0},"fresh case has no inferred discoveries")
 ck(s.dossier_rows("all").is_empty() and s.dossier_record("AWE-147").is_empty(),"unavailable and undiscovered names never enter archive projection")
 ck(not Archive.valid_history(["AWE-147"],s.dossier_definition),"unavailable record cannot be injected")
 ck(not Archive.valid_history(["AWE-001","AWE-001"],s.dossier_definition),"duplicate history rejected")
 lab(s)
 var packet="research-packet-lab-fam-001"
 ck(near(s,packet),"actual path to optional lab report")
 var physical=s.field_points().filter(func(p):return p.id==packet)[0]
 var offset=Vector2i(physical.x,physical.y)-s.position()
 if offset!=Vector2i.ZERO:ck(s.step(offset.x,offset.y),"optional packet never blocks legal movement")
 ck(s.dossier_counts().recovered==0,"walking across file does not silently collect it")
 var collected=s.recover_dossier_packet(packet,out+"/recovered-first.json")
 ck(collected.kind=="researchPacket" and collected.ids.size()==3,"packet recovered in native State and saved")
 ck(s.dossier_counts().recovered==3 and s.dossier_counts().declassified==0,"recovery does not invent binding")
 ck(s.dossier_record("AWE-001").passages.any(func(p):return p.redacted),"restricted passage displayed redacted")
 var hidden=s.dossier_definition.records["AWE-001"].passages.filter(func(p):return p.unlock=="registered")[0].text
 ck(not JSON.stringify(s.dossier_record("AWE-001")).contains(hidden),"raw restricted text excluded from projection")
 ck(not s.dossier_record("AWE-001").registered and s.dossier_record("AWE-001").art.is_empty(),"unregistered art withheld")
 ck(s.recover_dossier_packet(packet,out+"/duplicate.json").is_empty(),"duplicate pickup cannot award more")
 ck(not s.field_points().any(func(p):return p.id==packet),"collected packet removed from world")
 ck(s.dossier_rows("recovered","whisplet").size()==1 and s.dossier_rows("recovered","AXIOM").is_empty(),"search only exposed identities")
 ck(s.dossier_rows("recovered","","Memetic").size()>0 and s.dossier_rows("recovered","","Astral").is_empty(),"affinity filtering works")
 ck(s.save_case(out+"/before-bound.json"),"case before binding preserved")
 look(s,"starter1");ck(s.choose("AWE-001"),"actual voluntary binding")
 ck(s.dossier_record("AWE-001").registered and s.dossier_record("AWE-001").passages.all(func(p):return not p.redacted),"native registered partner declassifies recovered file")
 ck(s.dossier_record("AWE-002").passages.any(func(p):return p.redacted),"family member stays restricted")
 ck(s.dossier_counts().declassified==1 and s.save_case(out+"/both.json"),"two independent states persist")
 var restored=State.new()
 ck(restored.load_case(out+"/both.json") and restored.dossier_record("AWE-001").registered and restored.dossier_record("AWE-001").recovered,"actual save restoration")
 var reverse=State.new();lab(reverse);look(reverse,"starter4");ck(reverse.choose("AWE-004"),"actual prior registration")
 var prior=reverse.dossier_record("AWE-004")
 ck(prior.registered and not prior.recovered and prior.passages.is_empty(),"registered-first file is not magically recovered")
 ck(reverse.dossier_rows("awaiting").any(func(p):return p.id=="AWE-004"),"awaiting document filter")
 var second="research-packet-lab-fam-002";ck(near(reverse,second),"actual path to Patterned packet")
 var collected2=reverse.interact(second)
 ck(collected2.kind=="researchPacket" and reverse.dossier_record("AWE-004").passages.all(func(p):return not p.redacted),"recovered after registration immediately declassified")
 ck(reverse.save_case(out+"/reverse-both.json"),"reverse order persisted")
 var old=State.new();ck(old.load_case(OS.get_environment("LEGACY")),"067 legacy save loads")
 ck(old.g.dossierRecovered.is_empty() and old.dossier_rows("awaiting").size()>0,"legacy registration known; no inferred file recovery")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.start_case();ck(app.state.load_case(out+"/before-bound.json"),"real UI loads recovered but unbound fixture")
 app.load_map();await process_frame
 ck(app.world.get_node_or_null("Objects/Point_research-packet-lab-fam-002")!=null,"unrecovered packet has actual rendered field sprite")
 ck(app.world.get_node_or_null("Objects/Point_research-packet-lab-fam-001")==null,"recovered file is removed from actual map")
 app.show_research_archive("recovered","","AWE-001");await process_frame
 ck(app.layer.name=="ResearchArchive" and app.layer.find_child("ArchiveDocument",true,false)!=null,"actual native archive panel")
 var texts=app.layer.find_children("*","Label",true,false).map(func(l):return l.text)
 ck(texts.any(func(t):return "RESTRICTED" in t) and not texts.any(func(t):return hidden in t),"actual UI redaction and no textual leak")
 app.close_panel();ck(app.state.load_case(out+"/both.json"),"registered specimen fixture")
 app.load_map();await process_frame;app.show_research_archive("recovered","","AWE-001");await process_frame
 var unlocked=app.layer.find_children("*","Label",true,false).map(func(l):return l.text)
 ck(unlocked.any(func(t):return hidden in t) and app.layer.find_child("RegisteredSpecimenIllustration",true,false)!=null,"actual declassification and canonical art")
 app.queue_free();await process_frame
 print("SPECIMENS CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
