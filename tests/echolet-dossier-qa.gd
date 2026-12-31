extends SceneTree
const State=preload("res://scripts/State.gd")
var fails=0;var checks=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func encounter(s,desired:String="")->String:
 var seed0=int(s.g.ecology.seed)
 if not desired.is_empty():
  # Choose a deterministic valid PRNG seed for the fixture, never inject a spawn.
  var profile=s.active_habitat_profile(s.g.map)
  for seed in range(1,500):
   var trial=s.g.ecology.duplicate(true);trial.seed=seed
   for i in range(120):
    trial=State.Ecology.step(trial,s.g.map,profile,s.habitat_candidates(),s.position())
    var p=trial.regions.get(s.g.map,{}).get("spawn")
    if p!=null:break
   var record=trial.regions.get(s.g.map,{}).get("spawn")
   if record!=null and record.species==desired:s.g.ecology.seed=seed;break
 var move=Vector2i.ZERO
 for d in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
  if s.valid_cell(s.position()+d,s.map_data()) and s.point_at(s.position()+d).is_empty() and s.door_at(s.position()+d).is_empty():move=d;break
 if move==Vector2i.ZERO:return ""
 for i in range(250):
  if not s.habitat_point().is_empty() or s.g.battle!=null:break
  if not s.step(move.x,move.y):break
  move=-move
 for i in range(100):
  if s.g.battle!=null:break
  var p=s.habitat_point()
  if p.is_empty():return ""
  if s.nearby(str(p.id)):
   if desired=="AWE-081":s.save_case("user://echolet-nearby-unread.json")
   s.read_field_phenomenon(str(p.id));s.interact(str(p.id));break
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty() or route.steps.is_empty():return ""
  var step=route.steps[0];s.step(step.x,step.y)
 return str(s.g.battle.enemy.id) if s.g.battle!=null else ""
func run():
 var s=State.new()
 ck(s.load_case("user://echolet-dossier-ridge-legacy.json") and s.g.map=="broadcast_ridge","earned Broadcast Ridge entry")
 # This genuine earlier snapshot is suspended in an ordinary Relaygon fight.
 # Resolve that fight through native capture before navigating to a folio.
 if s.g.battle!=null:
  var finished=s.action("bind","Standard",0.0)
  ck(finished.get("bound",false) and s.g.battle==null,"complete prior saved ordinary encounter through native binding")
  if s.g.battle!=null:quit(1);return
 s.recover()
 var packet="research-packet-broadcast-fam-031"
 ck(s.dossier_record("AWE-081").is_empty(),"no speculative Echolet archive entry")
 ck(s.set_ecology_enabled(false),"pause regional encounters before authored route")
 var points=s.field_points().filter(func(p):return p.id==packet)
 ck(points.size()==1,"Echolet family has optional physical field folio")
 if points.size()!=1:quit(1);return
 var route=s.route(Vector2i(points[0].x,points[0].y))
 ck(not route.is_empty(),"actual legal route to the folio")
 for d in route.steps:
  if not s.step(d.x,d.y):ck(false,"follow reachable field path");quit(1);return
 var collected=s.interact(packet)
 ck(collected.get("kind","")=="researchPacket" and collected.ids==["AWE-081","AWE-082"],"family reports recovered without binding")
 if not collected.has("ids"):quit(1);return
 ck(s.dossier_record("AWE-081").passages.any(func(p):return p.redacted) and s.dossier_record("AWE-081").art.is_empty(),"unbound Echolet remains redacted")
 ck(s.dossier_record("AWE-082").passages.any(func(p):return p.redacted) and not s.dossier_record("AWE-082").registered,"seen boss does not register specimen")
 ck(s.dossier_record("AWE-081").classification=="Residual conversational echo","canonical registry classification")
 ck(s.set_ecology_enabled(true),"enable native habitat ecology")
 var encountered=encounter(s,"AWE-081");ck(encountered=="AWE-081","Echolet spawned by real ecology steps and contact")
 if encountered!="AWE-081":quit(1);return
 ck(s.bind_chance("Isolation")>0.0,"actual eligible Memetic containment")
 var anchor="Isolation" if s.g.anchors.get("Isolation",0)>0 else "Standard"
 var bound=s.action("bind",anchor,0.0)
 ck(bound.get("bound",false),"native contained Echolet")
 ck(s.dossier_record("AWE-081").registered and s.dossier_record("AWE-081").passages.all(func(p):return not p.redacted) and s.dossier_record("AWE-081").art.ends_with("AWE-081-front.png"),"actual binding reveals Echolet research and original art")
 ck(not s.dossier_record("AWE-082").registered and s.dossier_record("AWE-082").passages.any(func(p):return p.redacted),"Refrain remains separately classified")
 var idx=s.g.party.find_custom(func(p):return p.id=="AWE-081")
 if idx<0:quit(1);return
 var id=s.g.party[idx].specimen_id
 ck(not s.manifestation_details(idx).ready,"newly acquired specimen cannot evolve prematurely")
 ck(s.g.party[idx].moves.has("False Signal"),"initial techniques resolve actual move registry")
 var rounds=0
 # Use native attacks and XP share. In the isolated progression fixture only,
 # between encounters invoke existing State recovery to avoid spending hours
 # on repeated retreat routes; no direct XP or level assignments.
 for n in range(20):
  if s.manifestation_details(idx).ready:break
  s.recover()
  var enemy=encounter(s)
  if enemy.is_empty():break
  for j in range(30):
   if s.g.battle==null:break
   var active=s.g.party[int(s.g.active)]
   var opts=active.moves.filter(func(name):return s.data.moves[name].get("power",0)>0 and s.move_details(name).allowed)
   if opts.is_empty():break
   opts.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
   var result=s.action("move",opts[0],.01)
   if not result.get("ok",false):break
   if result.get("won",false):rounds+=1
  if s.g.battle!=null:break
  print("Earned win ",rounds," / Echolet level ",s.g.party[idx].level," XP ",s.g.party[idx].xp)
 ck(rounds>=1 and s.manifestation_details(idx).ready,"earned actual encounter XP satisfies nonstarter threshold")
 if s.manifestation_details(idx).ready:
  var prior=s.g.party[idx].duplicate(true)
  var result=s.manifest_partner(idx)
  ck(result.ok and result.to=="AWE-082","native nonstarter transformation")
  ck(s.g.party[idx].specimen_id==id and s.g.party[idx].level==prior.level and s.g.party[idx].xp==prior.xp,"same earned individual survives manifestation")
  ck(s.dossier_record("AWE-082").registered and s.dossier_record("AWE-082").passages.all(func(p):return not p.redacted) and s.dossier_record("AWE-082").art.ends_with("AWE-082-front.png"),"actual evolution reveals second dossier")
  ck(s.registry_details("AWE-082").bound and s.save_case("user://chapter2-earned-echolet-manifested.json"),"evolved form registered and saved")
  var restored=State.new();ck(restored.load_case("user://chapter2-earned-echolet-manifested.json") and restored.g.party[idx].specimen_id==id and restored.g.party[idx].id=="AWE-082","actual evolved save reopens")
 print("ECHOLET DOSSIER ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
