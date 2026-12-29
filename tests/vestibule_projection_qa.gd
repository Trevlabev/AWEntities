extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func ready_case(starter="AWE-004")->State:
 var s=State.new();s.choose(starter);s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true
 s.visit("motel");s.g.x=5;s.g.y=8;s.g.dir="down";return s
func run():
 var early=State.new();ck(not early.project_to_interstice().get("ok",false),"pre-clearance projection rejected")
 for starter in ["AWE-001","AWE-004","AWE-007"]:
  var s=ready_case(starter);s.g.party[0].hp-=3;s.g.party[0].pp["Strike"]=0
  var original=s.g.duplicate(true)
  ck(s.project_to_interstice().get("ok",false),"projection admitted "+starter)
  if s.g.map!="interstice":quit(1);return
  ck(s.position()==Vector2i(12,16) and s.g.party==original.party and s.g.visited==original.visited and s.g.steps==original.steps,"arrival without world or healing side effects")
  ck(not s.project_to_interstice().get("ok",false) and not s.begin_battle("AWE-010","wild","Standard Environment",false),"nested projection and battle blocked")
  ck(s.step(1,0) and s.g.steps==original.steps,"containment movement does not advance field steps")
  var path="user://ics-"+starter+".json";ck(s.save_case(path),"save inside Interstice")
  var restored=State.new();ck(restored.load_case(path) and restored.g.map=="interstice" and restored.position()==s.position(),"restore exact projected position")
  var forged=restored.g.duplicate(true);forged.vestibule.projection.x=1;forged.vestibule.projection.y=0
  ck(not restored.stage_portable_record(JSON.stringify({"native_version":1,"case":forged}).to_utf8_buffer()).ok,"invalid origin blocked")
  ck(restored.return_from_interstice().get("ok",false) and restored.g.map==original.map and restored.g.x==original.x and restored.g.y==original.y and restored.g.dir==original.dir,"exact safe return")
  ck(restored.g.flags==original.flags and restored.g.visited==original.visited and restored.g.steps==original.steps and restored.g.party[0].hp==original.party[0].hp and restored.g.party[0].pp==original.party[0].pp,"all canonical travel/party data preserved")
  ck(not restored.return_from_interstice().get("ok",false),"second return cannot mutate world")
 var s=ready_case()
 s.begin_battle("AWE-010","wild","Standard Environment",false)
 ck(not s.project_to_interstice().get("ok",false),"active battle prevents projection")
 s.g.battle=null;s.start_direct_exposure("motel:wild61")
 ck(not s.project_to_interstice().get("ok",false),"active direct ritual prevents projection")
 s.direct_exposure_action("withdraw")
 s.g.reserve.append(s.owned_unit("AWE-001"));s.learn("AWE-001",1,true)
 s.g.reserve.append(s.owned_unit("AWE-001"));s.g.reserve.append(s.owned_unit("AWE-061"));s.learn("AWE-061",1,true)
 var a=s.g.reserve[0].specimen_id;var b=s.g.reserve[1].specimen_id
 ck(s.project_to_interstice().ok,"projection with reserve")
 ck(s.interstice_specimens("autonomous").size()==2 and s.interstice_specimens("object").size()==1,"individual habitat membership from roster")
 ck(not s.interstice_experiment(a,"observe-relation").get("ok",false),"cannot remotely perform habitat experiment")
 var p=s.map_data().points.filter(func(x):return x.id=="interstice-autonomous")[0]
 var route=s.route(Vector2i(p.x,p.y));ck(not route.is_empty(),"actual walking route into habitat")
 for direction in route.steps:ck(s.step(direction.x,direction.y),"walk habitat")
 ck(s.interact("interstice-autonomous").get("kind")=="intersticeHabitat","normal point interaction")
 ck(s.interstice_experiment(a,"observe-relation").ok,"first specimen earned own discovery")
 var first_level=s.g.research["AWE-001"].level
 ck(not s.interstice_experiment(a,"observe-relation").get("ok",false),"repeat stimulus no farming")
 ck(s.interstice_experiment(b,"observe-relation").ok and s.g.research["AWE-001"].level==first_level,"second individual inherits no duplicate species reward")
 ck(s.g.reserve[0].ics.bond==4 and s.g.reserve[1].ics.bond==4,"independent individual bond")
 var path="user://ics-experiment.json";ck(s.save_case(path),"save discoveries")
 var reloaded=State.new();ck(reloaded.load_case(path) and reloaded.g.reserve[0].ics.discoveries==["observe-relation"],"discoveries persisted")
 ck(reloaded.exchange_partner(0,reloaded.g.party.size()) and reloaded.g.party[-1].specimen_id==a and reloaded.g.party[-1].ics.bond==4,"canonical exchange retains identity and bond")
 ck(reloaded.interstice_specimens("autonomous").size()==1,"habitat reflects actual remaining reserve")
 ck(reloaded.deposit_partner(reloaded.g.party.size()-1) and reloaded.g.reserve[-1].specimen_id==a and reloaded.g.reserve[-1].ics.bond==4,"deposit returns same specimen to habitat")
 ck(not reloaded.deposit_partner(0),"cannot deposit last active partner")
 for realm in ["astral_approach","dark_street"]:
  var h=ready_case();h.g.flags.astralAccess=true;h.g.flags.darkAccess=true
  h.visit(realm)
  # Pick a legal authored square, never an object or doorway.
  var valid=Vector2i(-1,-1)
  for y in range(int(h.map_data().height)):
   for x in range(int(h.map_data().width)):
    var cell=Vector2i(x,y)
    if h.valid_cell(cell,h.map_data()) and h.point_at(cell).is_empty() and h.door_at(cell).is_empty():valid=cell;break
   if valid.x>=0:break
  h.g.x=valid.x;h.g.y=valid.y;h.g.dir="left"
  ck(h.project_to_interstice().ok,"real realm projection "+realm)
  var file="user://ics-"+realm+".json";ck(h.save_case(file),"realm projected save")
  var h2=State.new()
  ck(h2.load_case(file) and h2.return_from_interstice().ok and h2.g.map==realm and h2.position()==valid and h2.g.dir=="left","realm exact physical return "+realm)
 print("VESTIBULE PROJECTION FAILURES ",failures);quit(1 if failures else 0)
