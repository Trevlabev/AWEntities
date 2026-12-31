extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0;var seen={}
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 var a=s.field_points().filter(func(p):return p.id==id)
 if a.is_empty():return {}
 if not go(s,Vector2i(a[0].x,a[0].y)):return {}
 return s.interact(id)
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func fixture(name:String)->State:
 var s=State.new()
 ck(s.load_case(OS.get_environment("FIXTURES")+"/"+name+".json"),"exact earned journey checkpoint "+name)
 s.set_ecology_enabled(false)
 return s
func collect(s):
 for p in s.vestigia_points():
  ck(p.research_packet and s.valid_cell(Vector2i(p.x,p.y),s.map_data()) and s.door_at(Vector2i(p.x,p.y)).is_empty(),"physically visible nonblocking evidence "+p.id)
  ck(go(s,Vector2i(p.x,p.y)),"ordinary route reaches "+p.id)
  var old=s.g.observations.duplicate();var credits=s.g.credits;var dossier=s.g.dossierRecovered.duplicate();var partner=s.g.party.duplicate(true)
  var r=s.recover_vestigia_packet(p.id,"user://records-"+p.id+".json")
  ck(r.get("kind","")=="dialogue" and not r.pages.is_empty(),"actual authored archival reading "+p.id)
  var newly=s.g.observations.filter(func(id):return id.begins_with("vestigia-vst-") and not id in old)
  ck(newly.size()>0 and newly.size()==r.get("pages",[]).size(),"one public page per recovered record")
  for id in newly:
   ck(s.vestigia_gate(State.VESTIGIA_RECORDS[id],s.g),"specific evidence gate "+id)
   seen[id]=true
  ck(credits==s.g.credits and dossier==s.g.dossierRecovered and partner==s.g.party,"no rewards, species registration or partner mutation")
  ck(s.recover_vestigia_packet(p.id,"user://records-"+p.id+".json").is_empty(),"one-time recovery until new record becomes eligible")
  var restored=State.new()
  ck(restored.load_case("user://records-"+p.id+".json") and newly.all(func(id):return id in restored.g.observations),"recovered institutional observations persist")
func run():
 var s=State.new();s.set_ecology_enabled(false)
 ck(not s.vestigia_gate(State.VESTIGIA_RECORDS["vestigia-vst-r01"],s.g) and not s.vestigia_gate(State.VESTIGIA_RECORDS["vestigia-vst-r24"],s.g),"clearance and future entry unavailable at new game")
 collect(s);look(s,"register");ck(s.register_recruit("Archive Test").ok,"actual registration")
 collect(s)
 var tampered=s.g.duplicate(true);tampered.observations.append("vestigia-vst-r24")
 ck(not s.stage_portable_record(JSON.stringify({"native_version":1,"case":tampered}).to_utf8_buffer()).ok,"forged premature future record rejected")
 s=fixture("chapter-before-rhea");collect(s);ck(not s.vestigia_gate(State.VESTIGIA_RECORDS["vestigia-vst-r08"],s.g),"Meridian file not available before actual contact")
 s=fixture("return-before-rupture");collect(s)
 ck(not s.vestigia_gate(State.VESTIGIA_RECORDS["vestigia-vst-r15"],s.g),"Key evidence gated by actual ritual trace")
 look(s,"story-keyrack");ck(s.key_ritual_action("place").ok,"actual object placement on earned motel route")
 ck(door(s,"hall"),"actual corridor route");look(s,"key-staff-hatch")
 ck(door(s,"motel"),"real return to key rack");look(s,"story-keyrack");ck(s.key_ritual_action("attest","staff","staff").bound,"actual attestation")
 ck(door(s,"hall"),"return to corridor");look(s,"key-staff-hatch");ck(s.use_artifact("key").ok,"real shortcut trace");ck(door(s,"motel"),"return for new dossier")
 collect(s)
 s=fixture("return-after-fold");collect(s)
 s=fixture("return-archive-before");collect(s)
 s=fixture("chapter-lost-property");collect(s)
 s=fixture("chapter-station");look(s,"dark-board");collect(s)
 s=fixture("right-of-return-full");collect(s)
 ck(door(s,"lab"),"actual post-epilogue lab revisit");collect(s)
 ck(door(s,"operations"),"actual return to operations");ck(door(s,"road"),"actual road revisit");ck(door(s,"motel"),"actual motel revisit after crisis");collect(s)
 var missing=State.VESTIGIA_RECORDS.keys().filter(func(id):return str(id).begins_with("vestigia-vst-") and not seen.has(id));print("MISSING ORIGINAL PACKET RECORDS ",missing)
 ck(seen.size()==24,"all 24 canonical authored public records accessed through actual game routes")
 print("VESTIGIA RECORDS ",checks," checks / ",fails," failures");quit(1 if fails else 0)
