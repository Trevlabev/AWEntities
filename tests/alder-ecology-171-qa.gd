extends SceneTree
const S=preload("res://scripts/State.gd")
var bad=0
var total=0
func ck(ok:bool,text:String):
 total+=1
 if ok:print("PASS "+text)
 else:bad+=1;push_error(text)
func _initialize():call_deferred("run")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var s=S.new()
 ck(s.load_case("user://alder-guardian-ready.json"),"genuine orchard record")
 s.set_ecology_enabled(false)
 ck(go(s,"research-packet-alder-habitat-fam-024"),"reachable field dossier at orchard ledger")
 var f=s.recover_dossier_packet("research-packet-alder-habitat-fam-024","user://alder-eco-new.json")
 ck(f.get("ids",[]).has("AWE-067") and s.dossier_record("AWE-067").recovered and not s.dossier_record("AWE-067").registered,"document recovery independent of binding")
 for pair in [["wild-alder-umbrellit","AWE-067","AWE-068","Rain Boundary"],["wild-alder-keyling","AWE-069","AWE-070","Lock the Relation"]]:
  var id=pair[0];var species=pair[1]
  ck(go(s,id),"actual approach "+species)
  ck(s.read_field_phenomenon(id).get("ok",false),"species-specific native observation "+species)
  var result=s.interact(id);ck(result.kind=="battle" and s.g.battle.enemy.id==species,"actual native battle "+species)
  if s.g.battle==null:quit(1);return
  var bind=s.action("bind","Standard",0.0)
  ck(bind.get("bound",false),"legal ordinary binding "+species)
  var index=s.g.party.find_custom(func(u):return u.id==species)
  var reserve=false
  if index<0:index=s.g.reserve.find_custom(func(u):return u.id==species);reserve=true
  ck(index>=0,"owned specimen "+species)
  if index<0:quit(1);return
  ck(not s.field_points().any(func(p):return p.id==id),"bound wild no longer on map")
  # Deterministic boundary fixture: exercise real level accrual, then the
  # same native transformation command used by the player. Not a simulated
  # entire journey of training.
  var roster=s.g.reserve if reserve else s.g.party
  var u=roster[index];var sid=u.specimen_id
  while int(u.level)<13:
   var award=S.Progression.award(s.data,u,14)
   u.merge(award.unit,true)
  var details=s.manifestation_details(index,reserve)
  ck(details.ready and details.next==pair[2],"native evolution opens at level 13")
  var m=s.manifest_partner(index,reserve);ck(m.ok and u.id==pair[2] and u.specimen_id==sid and u.moves.has(pair[3]),"native evolution preserves identity and adds signature")
  ck(s.save_case("user://alder-eco-new.json"),"new family progress saves")
  var reload=S.new();ck(reload.load_case("user://alder-eco-new.json") and reload.g.research[pair[2]].bound,"native family reload and earned registration")
 ck(s.dossier_record("AWE-067").registered and not str(s.dossier_record("AWE-067").art).is_empty(),"registered dossier exposes correct artwork")
 var legacy=S.new();ck(legacy.load_case("user://legacy-latchling-170.json") and legacy.g.battle!=null and legacy.g.battle.enemy.id=="AWE-023","genuine previously suspended Latchling battle preserved")
 if legacy.g.battle!=null:ck(legacy.action("retreat").get("ok",false),"legacy retreat permitted")
 print("ECOLOGY 171 "+str(total)+" checks / "+str(bad)+" failures");quit(int(bad>0))
