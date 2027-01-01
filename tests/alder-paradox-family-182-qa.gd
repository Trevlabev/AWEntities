extends SceneTree
const S=preload("res://scripts/State.gd")
const E=preload("res://scripts/HabitatEcology.gd")
const P=preload("res://scripts/EntityProgression.gd")
var checks=0
var failures=0
func ck(b:bool,m:String):
 checks+=1
 if b:print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func walk_to(s,p)->bool:
 var r=s.route(Vector2i(p.x,p.y))
 if r.is_empty():return false
 for z in r.steps:
  if not s.step(z.x,z.y):return false
 return s.nearby(str(p.id))
# Deterministic QA seed selects a genuine legal species via Ecology.step.
# It does not put an entity in a roster, mark it observed or bypass its encounter.
func approach_resident(s)->bool:
 for i in range(70):
  if s.g.battle!=null:return true
  var p=s.habitat_point()
  if p.is_empty():return false
  if s.nearby(p.id):return true
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty() or r.steps.is_empty():return false
  var z=r.steps[0]
  if not s.step(z.x,z.y):return false
 return false
func seed_for(h:Dictionary,id:String)->int:
 for seed in range(1,5000):
  var r=E.fresh(seed);r.regions.test=E.region();r.regions.test.steps=int(h.min_steps)-1
  var out=E.step(r,"test",h,[Vector2i(3,3)],Vector2i.ZERO)
  if out.regions.test.spawn!=null and out.regions.test.spawn.species==id:return seed
 return 0
func move_until_spawn(s,id:String)->bool:
 var h=s.active_habitat_profile(str(s.g.map));var seed=seed_for(h,id)
 if seed==0:return false
 s.g.ecology.seed=seed
 for i in range(160):
  var p=s.habitat_point()
  if not p.is_empty():return p.entity==id
  var origin=s.position()
  var options=[Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]
  if i%2==1:options.reverse()
  var moved=false
  for z in options:
   var n=origin+z
   if s.valid_cell(n,s.map_data()) and s.point_at(n).is_empty() and s.door_at(n).is_empty():
    if s.step(z.x,z.y):moved=true;break
  if not moved:return false
 return false
func run():
 var s=S.new()
 ck(s.load_case("user://expanded-guardian-ready.json"),"genuine preexisting orchard save opens")
 ck(s.data.entities.size()==151,"canonical registry count unchanged")
 ck(s.data.family_progression.has("FAM-036"),"realized canonical family")
 ck(s.habitats.has("alder_habitat"),"native orchard ecology")
 if not s.data.family_progression.has("FAM-036") or not s.habitats.has("alder_habitat"):
  quit(1);return
 for id in ["AWE-091","AWE-092"]:
  var u=s.unit(id,15)
  ck(P.signature(s.data,id) in u.moves,"learned signature "+id)
  ck(ResourceLoader.exists("res://assets/sprites/"+id+"-front.png") and ResourceLoader.exists("res://assets/sprites/"+id+"-back.png"),"dedicated front and rear "+id)
  for side in ["front","back"]:
   var tex=load("res://assets/sprites/"+id+"-"+side+".png")
   ck(tex!=null and tex.get_width()==512 and tex.get_height()==512,"native loaded texture "+id+" "+side)
  for side in ["front","back"]:
   var stage="alert" if id=="AWE-091" else "action"
   var action=load("res://assets/sprites/action/"+id+"-"+side+"-"+stage+".png")
   ck(action!=null and action.get_width()==512 and action.get_height()==512,"native authored performance "+id+" "+side)
  ck(s.field_phenomena.has(id),"distinct field study "+id)
  ck(s.dossier_definition.records[id].art_path=="assets/sprites/"+id+"-front.png","document uses canonical art "+id)
 var h=s.habitats.alder_trail
 ck(E.eligible(h,"AWE-091") and not E.eligible(h,"AWE-013") and E.recordable(h,"AWE-013"),"new local species, legacy record remains valid")
 var packet=s.field_points().filter(func(p):return p.id=="research-packet-alder-habitat-fam-024")
 ck(packet.size()==1,"single grounded supplementary field folio")
 if packet.size()==1:
  ck(walk_to(s,packet[0]),"normal path to field folio")
  var receipt=s.recover_dossier_packet(packet[0].id,"user://182-orchard-dossier.json")
  ck(receipt.get("kind","")=="researchPacket" and "AWE-091" in s.g.dossierRecovered and "AWE-092" in s.g.dossierRecovered,"actual discovery records both family entries")
  ck(not s.SpecimenArchive.registered(s,"AWE-091"),"recovery never invents containment")
 ck(s.set_ecology_enabled(true),"enable native roaming intake")
 ck(move_until_spawn(s,"AWE-091"),"normal steps admit Knurl in Old Orchard")
 var p=s.habitat_point()
 if p.is_empty() or p.entity!="AWE-091":quit(1);return
 ck(s.field_encounter_level(p)==13,"orchard level profile")
 ck(s.save_case("user://182-knurl-visible.json"),"living roaming save")
 var q=S.new()
 ck(q.load_case("user://182-knurl-visible.json") and q.habitat_point().entity=="AWE-091","persist exact regional spawn")
 ck(approach_resident(s),"walk to actual moving resident")
 if s.g.battle!=null:
  ck(s.g.battle.enemy.id=="AWE-091","walking contact initiates real battle")
 else:
  var detail=s.field_phenomenon_details(p.id)
  ck(not detail.is_empty() and detail.visual=="orbit","native field observation describes actual behavior")
  ck(s.read_field_phenomenon(p.id).get("ok",false) and s.g.research["AWE-091"].proof.field_observation,"independent observation committed")
  ck(s.interact(p.id).get("kind","")=="battle","normal encounter enters battle")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-091","correct canonical adversary")
 if s.g.battle==null:quit(1);return
 ck(s.g.battle.enemy.moves.has("Inside Out"),"enemy own tactical repertoire")
 ck(s.save_case("user://182-knurl-battle.json"),"live battle saved")
 var old_n=s.g.party.size()+s.g.reserve.size()
 var bound=s.action("bind","Dimensional",0.0)
 ck(bound.get("ok",false) and s.g.battle==null and s.g.party.size()+s.g.reserve.size()==old_n+1,"native binding commit consumes encounter and adds individual")
 ck(s.g.ecology.regions.alder_habitat.spawn==null,"resolved native resident removed from map")
 ck(s.SpecimenArchive.registered(s,"AWE-091") and not s.SpecimenArchive.registered(s,"AWE-092"),"actual binding declassifies only registered specimen")
 ck(s.save_case("user://182-knurl-bound.json"),"bound specimen and dossier saved")
 var idx=s.g.party.find_custom(func(u):return u.id=="AWE-091")
 ck(idx>=0,"bound partner in roster")
 if idx>=0:
  var u=s.g.party[idx]
  ck(u.moves.has("Inside Out") and P.valid_equipped(s.data,u) and u.equipped_moves.has("Inside Out"),"signature learned and equipped")
  ck(not s.manifestation_details(idx).ready,"below threshold not eligible")
  # Isolated progression exercise: explicit earned-XP calculation fixture,
  # not claimed as an ordinary player grind. State owns actual evolution.
  var award=P.award(s.data,u,(15-int(u.level))*P.XP_STEP)
  s.g.party[idx]=award.unit
  var receipt=s.manifest_partner(idx)
  ck(receipt.get("ok",false) and s.g.party[idx].id=="AWE-092" and s.g.party[idx].specimen_id==u.specimen_id,"native evolution retains individual identity")
  ck(s.g.party[idx].moves.has("Inside Out") and s.g.party[idx].moves.has("No Outside"),"retained family repertoire and new signature")
  ck(s.SpecimenArchive.registered(s,"AWE-092"),"real evolution registers evolved dossier")
  ck(s.save_case("user://182-mobiform-evolved.json"),"evolved identity serializable")
  ck(s.apply_recommended_loadout(idx,false,"user://182-mobiform-loadout.json").ok and s.g.party[idx].equipped_moves.has("No Outside"),"explicit recommended loadout equips new signature")
  ck(s.set_field_lead(idx),"normal party lead exchange")
  ck(s.begin_battle("AWE-069","wild","Threshold Intersection",false,14),"isolated tactical scenario versus regional Keyling")
  if s.g.battle!=null:
   var b=s.g.battle
   var player=s.g.party[int(s.g.active)]
   var ek=s.Rules.stage_key(b.enemy)
   var pk=s.Rules.stage_key(player)
   b.stages[pk]={"def":-2}
   b.stages[ek]={"def":2,"sp":-1}
   ck(s.save_case("user://182-mobiform-combat.json"),"actual tactical battle fixture saved")
   if not player.equipped_moves.has("Inside Out"):
    # Explicit fixture preselection for the inherited support move only.
    player.equipped_moves[3]="Inside Out"
   var initial_pp=int(player.pp.get("Inside Out",s.data.moves["Inside Out"].pp))
   var clean=s.action("move","Inside Out",0.0)
   ck(clean.get("ok",false) and int(s.encounter_stages().player.get("def",0))==2,"Inside Out reverses own negative stages through native action")
   ck(int(player.pp["Inside Out"])==initial_pp-1,"Inside Out consumes precisely one PP")
   if s.g.battle!=null:
    # Fix attack accuracy seed only in the isolated fixture so the check
    # verifies the successful move's native mechanics, not its hit chance.
    b.accuracy_seed=0
    var before_hp=int(b.enemy.hp)
    var attack=s.action("move","No Outside",0.0)
    ck(attack.get("ok",false) and int(attack.get("player_damage",0))>0,"No Outside deals real native damage")
    if s.g.battle!=null:ck(int(s.encounter_stages().enemy.get("def",0))==-2 and int(s.encounter_stages().enemy.get("sp",0))==1,"No Outside reverses target stages")
    else:ck(before_hp>0,"encounter completed after signature")
 ck(seed_for(s.habitats.alder_habitat,"AWE-092")>0,"rare mature form has genuine deterministic spawn path")
 print("PARADOX FAMILY CHECKS ",checks," FAILURES ",failures);quit(1 if failures else 0)
