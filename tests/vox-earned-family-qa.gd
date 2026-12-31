extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,msg:String)->bool:
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
 return ok
func _initialize():call_deferred("run")
func walk(s:State,target:Vector2i)->bool:
 if s.position()==target:return true
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func door(s:State,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return walk(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func at(s:State,id:String)->bool:
 for p in s.field_points():
  if p.id==id:return walk(s,Vector2i(p.x,p.y)) and s.nearby(id)
 return false
func approach(s:State,id:String)->bool:
 for attempt in range(90):
  if s.g.battle!=null:return false
  if s.nearby(id):return true
  var p=s.habitat_point()
  if p.is_empty() or p.id!=id:return false
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty() or route.steps.is_empty():return false
  var d=route.steps[0]
  if not s.point_at(s.position()+d).is_empty():return false
  if not s.step(d.x,d.y):return false
 return false
func spawn(s:State)->Dictionary:
 for i in range(120):
  if not s.habitat_point().is_empty():return s.habitat_point()
  if s.g.battle!=null:return {}
  for d in ([Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP] if i%2==0 else [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]):
   var pos=s.position()+d
   if s.door_at(pos).is_empty() and s.point_at(pos).is_empty() and s.valid_cell(pos,s.map_data()) and s.step(d.x,d.y):break
 return {}
func recover_ridge(s:State)->bool:
 s.set_ecology_enabled(false)
 if not at(s,"chapter2-rest"):print("REST APPROACH FAIL ",s.g.map," ",s.position()," ",s.g.battle);return false
 var r=s.chapter2_action("chapter2-rest","rest","user://vox-training.json")
 s.set_ecology_enabled(true)
 print("REST ",r," ",s.position())
 return r.get("ok",false)
func bind_target(s:State,id:String)->Dictionary:
 var base=s.g.duplicate(true)
 for seed in range(2,200):
  s.g=base.duplicate(true)
  # Controlled deterministic RNG coverage only: all spawns and approach steps use native State.
  s.g.ecology=State.Ecology.fresh(seed)
  var p=spawn(s)
  if p.is_empty() or p.entity!=id or not approach(s,p.id):continue
  ck(s.read_field_phenomenon(p.id).ok,"actual field observation "+id)
  ck(s.save_case("user://vox-field-"+id+".json"),"exact field encounter record "+id)
  if not ck(s.interact(p.id).get("kind","")=="battle" and s.g.battle.enemy.id==id,"native encounter "+id):return {}
  ck(s.g.battle.enemy.level== (13 if id=="AWE-099" else 16),"regional encounter level")
  var detail=s.bind_details("Isolation")
  if not ck(detail.can_attempt and detail.chance>0.0,"nonzero legitimate matching anchor chance"):return {}
  # A deterministic successful roll verifies binding logic without changing HP or inventory.
  var result=s.action("bind","Isolation",0.0)
  if not ck(result.get("bound",false),"actual containment "+id):return {}
  ck(s.habitat_point().is_empty(),"bound manifestation is consumed")
  for u in s.g.party+s.g.reserve:
   if u.id==id:return u
 return {}
func run():
 var s=State.new()
 if not ck(s.load_case("user://morrowcall-qa-ended.json"),"earned Relay closure record loads"):quit(1);return
 ck(s.g.deadAirChapter.relay.phase=="closed" and s.g.deadAirChapter.relay.delivered,"earned delivery and closed case")
 s.set_ecology_enabled(false)
 ck(door(s,"switchback_village") and door(s,"broadcast_ridge"),"walk actual return route to ridge")
 if not ck(at(s,"research-packet-broadcast-fam-040"),"walk to newly admitted field dossier"):quit(1);return
 var p=s.recover_dossier_packet("research-packet-broadcast-fam-040","user://vox-folio.json")
 ck(p.get("ids",[]).size()==2 and s.dossier_record("AWE-099").passages.any(func(x):return x.redacted),"two recovered records initially redacted")
 var ant=bind_target(s,"AWE-099")
 if not ck(not ant.is_empty(),"Antennit obtained by field contact"):quit(1);return
 var sid=str(ant.specimen_id)
 ck(s.dossier_record("AWE-099").registered and s.dossier_record("AWE-099").passages.all(func(x):return not x.redacted),"binding declassifies only the corresponding record")
 ck(not s.dossier_record("AWE-100").registered,"evolved form remains restricted")
 ck(s.project_to_interstice().ok,"native anchored projection")
 var index=s.g.party.find_custom(func(u):return u.specimen_id==sid)
 ck(index>=0 and s.deposit_partner(index),"deposit captured individual")
 ck(at(s,"interstice-autonomous"),"walk to actual autonomous habitat")
 ck(s.interstice_specimens("autonomous").any(func(u):return u.specimen_id==sid),"individual visible in proper habitat")
 ck(s.interstice_experiment(sid,"signal-filter-study").ok,"native signal filtering experiment")
 ck(not s.interstice_experiment(sid,"signal-filter-study").ok,"same experiment cannot repeat reward")
 ck(s.exchange_partner(s.interstice_reserve_index(sid),s.g.party.size()),"actual return to party")
 ck(s.return_from_interstice().ok and s.g.map=="broadcast_ridge","physical return anchor preserved")
 ck(s.save_case("user://vox-observed.json"),"save captured individual and experiment")
 var restored=State.new()
 ck(restored.load_case("user://vox-observed.json"),"reload after field and interstice")
 var u=restored.g.party.filter(func(v):return v.specimen_id==sid)[0]
 ck(u.ics.discoveries.has("signal-filter-study") and restored.g.research["AWE-099"].proof["ics_signal-filter-study"],"individual proof persists")
 ck(not restored.manifestation_details(restored.g.party.find_custom(func(v):return v.specimen_id==sid)).ready,"research alone does not skip level")
 var relay=bind_target(restored,"AWE-100")
 ck(not relay.is_empty(),"rare mature form can be contained directly")
 ck(restored.dossier_record("AWE-100").registered and restored.dossier_record("AWE-100").passages.all(func(x):return not x.redacted),"separate bound mature form declassifies its report")
 ck(restored.save_case("user://vox-both.json"),"save after both actual captures")
 # Training through real ordinary contact; native shared XP and recovery.
 for encounter in range(18):
  var ant_idx=restored.g.party.find_custom(func(v):return v.specimen_id==sid)
  if restored.g.party[ant_idx].level>=16:break
  if not recover_ridge(restored):break
  var point=spawn(restored)
  if restored.g.battle==null:
   if point.is_empty():print("SPAWN FAIL ",encounter);continue
   var reached=approach(restored,point.id)
   if restored.g.battle==null:
    if not reached:print("APPROACH FAIL ",encounter);continue
    if not restored.interact(point.id).get("kind","")=="battle":print("INTERACT FAIL ",encounter);continue
  # Early rounds use the healthiest actual party member and its best legal attack.
  for turn in range(20):
   if restored.g.battle==null:break
   var active=restored.g.party[int(restored.g.active)]
   if active.hp<10:
    var idx=restored.g.party.find_custom(func(v):return v.specimen_id!=active.specimen_id and v.hp>20)
    if idx>=0 and restored.action("switch",str(idx),0).ok:continue
   var best="";var damage=-1
   for name in restored.equipped_techniques(active):
    var details=restored.move_details(name)
    if details.allowed and details.damage>damage and details.power>0:best=name;damage=details.damage
   if best.is_empty():best="Strain"
   var result=restored.action("move",best,0)
   if not result.get("ok",false):print("MOVE FAIL ",best," ",result);break
  if restored.g.battle!=null:restored.action("retreat","",0)
  print("TRAIN ",encounter," ",restored.g.map," ",restored.g.party[restored.g.party.find_custom(func(v):return v.specimen_id==sid)].level," ",restored.g.party[restored.g.party.find_custom(func(v):return v.specimen_id==sid)].xp)
  if restored.g.map!="broadcast_ridge":break
 var ix=restored.g.party.find_custom(func(v):return v.specimen_id==sid)
 var original=restored.g.party[ix]
 ck(original.level>=16,"level 16 earned via real shared battle experience")
 if original.level>=16:
  ck(restored.manifestation_details(ix).ready,"active partner is eligible after earned growth and own discovery")
  ck(restored.manifest_partner(ix).ok,"actual native manifestation")
  ck(restored.g.party[ix].id=="AWE-100" and restored.g.party[ix].specimen_id==sid,"same individual now Relaygon")
  ck(restored.g.party[ix].moves.has("Dissonant Resolution") and restored.g.party[ix].moves.has("Harmonic Shelter"),"mature moves learned")
  ck(restored.save_case("user://vox-evolved.json"),"actual evolved record serialized")
  var final=State.new()
  ck(final.load_case("user://vox-evolved.json") and final.g.party.any(func(v):return v.id=="AWE-100" and v.specimen_id==sid and v.ics.discoveries.has("signal-filter-study")),"earned evolution plus identity restored")
 print("VOX EARNED ",checks," checks / ",fails," failures")
 quit(int(fails>0))
