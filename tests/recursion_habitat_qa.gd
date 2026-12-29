extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:fails+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 for row in [["AWE-050","AWE-051","recurro-interval-study","ourochron-closed-interval-study"],["AWE-056","AWE-057","erratick-surface-study","contradict-mutual-condition-study"]]:
  var s=State.new()
  var path="user://recursion-"+row[0]+".json"
  # The preceding UI journey persisted the actual battle-earned evolved specimen.
  ck(s.load_case(path),"native evolved record "+row[1])
  if s.g.party.is_empty() or s.g.party[0].id!=row[1]:continue
  var sid=s.g.party[0].specimen_id
  var origin=s.g.map
  ck(s.project_to_interstice().ok,"native projection from prior encounter environment "+row[1])
  if s.g.map!="interstice":continue
  ck(s.deposit_partner(0),"deposit actual evolved specimen "+row[1])
  var point=s.map_data().points.filter(func(p):return p.id=="interstice-autonomous")[0]
  var route=s.route(Vector2i(point.x,point.y))
  ck(not route.is_empty(),"actual mapped habitat route")
  for step in route.get("steps",[]):ck(s.step(step.x,step.y),"canonical field step")
  var specimens=s.interstice_specimens("autonomous")
  ck(specimens.any(func(u):return u.specimen_id==sid and u.species==row[1]),"stable occupied habitat "+row[1])
  var response=s.interstice_experiment(sid,row[3])
  ck(response.ok and response.bond==15,"evolved specimen unique observation "+row[1])
  var before=s.g.duplicate(true)
  ck(not s.interstice_experiment(sid,row[3]).ok and s.g==before,"repeat cannot reward twice "+row[1])
  ck(s.exchange_partner(s.interstice_reserve_index(sid),s.g.party.size()),"real party return "+row[1])
  ck(s.g.party[-1].ics.discoveries.has(row[3]) and s.g.party[-1].specimen_id==sid,"preserve discovered relation "+row[1])
  ck(s.return_from_interstice().ok and s.g.map==origin,"return to existing physical anchor")
  var out_path="user://recursion-habitat-"+row[1]+".json"
  ck(s.save_case(out_path),"save discovery and evolution")
  var re=State.new();ck(re.load_case(out_path) and re.g.party[-1].specimen_id==sid and re.g.party[-1].ics.bond==15,"restore evolved relation and bond")
 print("RECURSION HABITAT ",checks," checks ",fails," failures");quit(1 if fails else 0)
