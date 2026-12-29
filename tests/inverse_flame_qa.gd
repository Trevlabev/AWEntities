extends SceneTree
const State=preload("res://scripts/State.gd")
var count=0
var fail=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var folder=OS.get_environment("INVERSE_FIXTURES")
 var s=State.new()
 ck(s.load_case(folder+"/bound-dark_street-AWE-083.json"),"actual roaming encounter capture restores")
 var index=s.g.party.find_custom(func(u):return u.id=="AWE-083")
 ck(index>=0,"Unlit in actual party")
 if index<0:quit(1);return
 var u=s.g.party[index];var sid=u.specimen_id;var own_level=int(u.level)
 ck(own_level==9 and u.moves.has("Inverse Flame") and u.maxHp>=42,"authored region level and signature retained on capture")
 ck(s.g.research["AWE-083"].proof.field_observation,"earned native field observation")
 ck(s.g.ecology.regions.dark_street.spawn==null,"captured manifested specimen removed from map")
 ck(not s.manifestation_details(index).ready,"level and personal evidence required")
 # Controlled progression boundary: the real captured specimen receives the
 # exact canonical XP-award function output for deterministic level-12 testing.
 var leveled=State.Progression.award(s.data,u,State.Progression.XP_STEP*(12-own_level)).unit
 u.merge(leveled,true)
 ck(int(u.level)==12 and not s.manifestation_details(index).ready,"level threshold alone cannot bypass individual experiment")
 ck(s.project_to_interstice().ok,"actual physical projection")
 ck(s.deposit_partner(index),"deposit exact captured specimen into habitat")
 var habitat=s.interstice_specimens("autonomous")
 ck(habitat.any(func(x):return x.specimen_id==sid and x.species=="AWE-083"),"same specimen visible in actual autonomous habitat")
 ck(not s.interstice_experiment(sid,"inverse-flame-study").get("ok",false),"remote experiment cannot commit")
 var point=s.map_data().points.filter(func(p):return p.id=="interstice-autonomous")[0]
 var route=s.route(Vector2i(point.x,point.y))
 ck(not route.is_empty(),"actual habitat route")
 for direction in route.steps:ck(s.step(direction.x,direction.y),"walk to habitat")
 ck(s.interact("interstice-autonomous").get("kind")=="intersticeHabitat","actual interaction")
 ck(s.interstice_experiment(sid,"inverse-flame-study").get("ok",false),"performed specimen-specific lamp experiment")
 ck(not s.interstice_experiment(sid,"inverse-flame-study").get("ok",false),"no duplicate experiment gain")
 ck(s.return_from_interstice().ok,"physical return to original Dark Place position")
 var idx=s.interstice_reserve_index(sid);ck(idx>=0,"reserve identity")
 ck(s.exchange_partner(idx,s.g.party.size()),"same specimen returns to active roster")
 var k=s.g.party.size()-1;var pre=s.g.party[k].duplicate(true)
 ck(s.manifestation_details(k).ready,"level and individual field+experiment required")
 ck(s.save_case("user://unlit-manifestation-ready.json"),"ready-state checkpoint")
 ck(s.manifest_partner(k).ok,"actual canonical manifestation")
 var after=s.g.party[k]
 ck(after.id=="AWE-084" and after.specimen_id==sid and after.level==pre.level and after.xp==pre.xp and after.ics==pre.ics,"evolution preserves identity, growth, individual bond")
 ck(after.moves.has("Inverse Flame") and after.moves.has("Hollow Mantle") and after.maxHp>pre.maxHp,"learned signature retained; new form gains Hollow Mantle")
 ck(s.save_case("user://blackwick-evolved.json"),"save after real manifestation")
 var restored=State.new();ck(restored.load_case("user://blackwick-evolved.json") and restored.g.party[k]==after,"actual save restores new family")
 var direct=State.new();ck(direct.load_case(folder+"/bound-dark_underpass-AWE-084.json"),"actual rare Underpass Blackwick capture restores")
 var black=direct.g.party.filter(func(p):return p.id=="AWE-084")
 ck(black.size()==1 and int(black[0].level)==12 and black[0].moves.has("Hollow Mantle"),"rare evolved encounter retains regional level")
 var pending=State.new()
 ck(pending.load_case(folder+"/actual-habitat-dark_underpass-AWE-084.json"),"restore actual roaming specimen before combat")
 var spawn=pending.habitat_point();var original_serial=pending.g.ecology.regions.dark_underpass.spawn.serial
 ck(pending.interact(spawn.id).get("kind","")=="battle","Blackwick encounter from real adjacent point")
 ck(not pending.g.observations.has(spawn.id),"temporary roaming ID never contaminates chapter observations")
 ck(pending.save_case("user://blackwick-pending.json"),"pending Underpass battle checkpoint")
 var resume=State.new();ck(resume.load_case("user://blackwick-pending.json"),"pending battle restores through actual topology")
 ck(resume.g.battle.enemy.id=="AWE-084" and resume.g.battle.enemy.level==12 and resume.g.battle.habitat_spawn.serial==original_serial,"enemy and roaming identity persist")
 var retreat=resume.action("retreat","")
 ck(resume.g.battle==null and resume.g.ecology.regions.dark_underpass.spawn.serial==original_serial,"escaping restores same roaming specimen")
 ck(resume.save_case("user://blackwick-retreated.json"),"retreat saves without phantom chapter observation")
 for id in ["AWE-083","AWE-084"]:
  for side in ["front","back"]:
   for pose in ["alert","action"]:
    ck(ResourceLoader.exists("res://assets/sprites/action/"+id+"-"+side+"-"+pose+".png"),"original authored "+id+" "+side+" "+pose)
 print("INVERSE FLAME ",count," checks ",fail," failures");quit(1 if fail else 0)
