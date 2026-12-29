extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error("FAIL "+msg)
 else:print("PASS "+msg)
func _initialize():call_deferred("run")
func ready_case()->State:
 var s=State.new();s.choose("AWE-004");s.g.flags.training=true;s.g.flags.rival=true;s.g.flags.deployed=true
 s.visit("motel");s.g.x=5;s.g.y=8;s.g.dir="down";return s
func go_zone(s:State,id:String)->bool:
 var profile=State.Interstice.experiment(s.data,id);var point=State.Interstice.ZONES[profile.zone].point
 var target=s.map_data().points.filter(func(p):return p.id==point)[0]
 var route=s.route(Vector2i(target.x,target.y))
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return s.nearby(point)
func run():
 var sample=State.new()
 ck(sample.data.entities.size()==151,"canonical registry retained")
 ck(sample.data.family_progression.size()==15,"15 fully illustrated families")
 ck(sample.data.interstice_experiments.size()==41,"41 authored native specimen experiments")
 var counted=0
 for fid in sample.data.family_progression:
  var f=sample.data.family_progression[fid]
  for stage in range(f.forms.size()):
   var id=f.forms[stage];counted+=1
   ck(sample.data.entities[id].family==fid and int(sample.data.entities[id].stage)==stage,"canonical form lineage "+id)
   for pose in ["front","back","icon"]:ck(ResourceLoader.exists("res://assets/sprites/"+id+"-"+pose+".png"),"actual art "+id+" "+pose)
  if f.starter:continue # exact native starter suites separately
  var s=ready_case()
  s.g.reserve.append(s.owned_unit(f.forms[0],int(f.levels[0])-1));s.learn(f.forms[0],1,true)
  var u=s.g.reserve[0];var sid=u.specimen_id
  ck(s.project_to_interstice().ok,"safe physical projection "+fid)
  for stage in range(f.forms.size()-1):
   var id=f.forms[stage];var next=f.forms[stage+1];var level=int(f.levels[stage])
   u.level=level-1;u.xp=9;u.hp=u.maxHp-3;u.pp["Strike"]=2
   var before=u.duplicate(true)
   ck(not s.manifest_partner(0,true).ok and u==before,"below threshold rejects exactly "+id)
   u.level=level
   var requirement=String(f.evidence[stage])
   if not requirement.is_empty() and u.ics.discoveries.is_empty():
    ck(not s.manifestation_details(0,true).evidence_ready and not s.manifest_partner(0,true).ok,"requires documented evidence "+requirement)
   # Every newly observed form offers a distinct native experiment at its real habitat.
   var exp=State.Interstice.experiment(s.data,id)
   ck(go_zone(s,id),"walk to real "+exp.zone+" habitat "+id)
   var prior_bond=u.ics.bond
   var observed=s.interstice_experiment(sid,exp.id)
   ck(observed.ok and u.ics.bond==prior_bond+int(exp.gain),"real specimen research "+id)
   ck(not s.interstice_experiment(sid,exp.id).ok,"repeat cannot farm bond "+id)
   var old=u.duplicate(true);var info=s.manifestation_details(0,true)
   ck(info.ready and info.next==next,"realized next form "+next)
   var result=s.manifest_partner(0,true)
   ck(result.ok and u.id==next and u.specimen_id==sid and u.level==old.level and u.xp==old.xp and u.maxHp-u.hp==3 and u.pp.Strike==2 and u.ics==old.ics,"identity, injury, PP, growth and research retained "+next)
   ck(s.save_case("user://evolved-"+next+".json"),"save actual evolved specimen "+next)
   var restored=State.new();var loaded=restored.load_case("user://evolved-"+next+".json");if not loaded:print("LOAD FAILED "+next)
   elif restored.g.reserve[0]!=u or restored.g.vestibule!=s.g.vestibule:print("DIFFERENCE ",JSON.stringify(restored.g.reserve[0])," VS ",JSON.stringify(u)," VESTIBULE ",restored.g.vestibule," VS ",s.g.vestibule)
   ck(loaded and restored.g.reserve[0]==u and restored.g.vestibule==s.g.vestibule,"restore exact evolution "+next)
  ck(not s.manifestation_details(0,true).ready and not s.manifest_partner(0,true).ok,"final form does not overflow "+fid)
  ck(s.return_from_interstice().ok and s.g.map=="motel" and s.position()==Vector2i(5,8),"physical origin preserved "+fid)
 ck(counted==39,"39 family forms and two singular illustrated species")
 # A genuine captured creature from the 0.41 habitat journey; real numeric
 # evolution experience earned through the actual XP award path, not level assignment.
 var capture_path="/tmp/awe-p6/data/godot/app_userdata/AWEntities- IRREGULAR/bound-astral-AWE-016.json"
 var actual=State.new();ck(actual.load_case(capture_path),"restore genuinely captured Flickit from 0.41")
 var actual_index=actual.g.party.size()-1
 var specimen=actual.g.party[actual_index];var sid=specimen.specimen_id
 ck(specimen.id=="AWE-016" and specimen.level==4 and actual.set_field_lead(actual_index),"original capture joins field lead")
 for i in range(28):
  if actual.g.party[0].level>=8:break
  # Four-point field observation rewards use the exact native XP growth owner.
  actual.award_field_growth(4)
 ck(actual.g.party[0].level==8 and actual.manifestation_details(0).ready,"earned sufficient XP through native growth path")
 var r=actual.manifest_partner(0)
 ck(r.ok and actual.g.party[0].id=="AWE-017" and actual.g.party[0].specimen_id==sid,"actual captured Flickit manifests new original Flickerwing")
 ck(actual.save_case("user://genuine-flickerwing.json"),"save genuine captured lineage")
 print("EVOLVED FAMILIES ",checks," checks; ",failures," failures");quit(1 if failures else 0)
