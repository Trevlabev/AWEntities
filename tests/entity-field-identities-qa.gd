extends SceneTree
# QA fixture only: controlled combat states isolate the same native forecast,
# action resolution and save/reload boundary used by ordinary encounters.
const S=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;printerr("FAIL "+msg)
func _initialize():call_deferred("run")
func fixture(id:String,enemy:String="AWE-016"):
 var s=S.new();s.set_ecology_enabled(false)
 s.g.party=[s.owned_unit(id,16)];s.g.active=0
 s.begin_battle(enemy,"wild","Standard Environment",false,12)
 return s
func trigger(b:Dictionary,unit:Dictionary,enemy_side:bool,key:String):
 var prefix="player_" if enemy_side else ""
 if key in ["mark","fear","suppression"]:b.status[prefix+key]=2
 else:b.conditions.major[R.stage_key(unit)]={"kind":key,"remaining":2,"applied_turn":0}
func verify_species(id:String,m:String,condition:String,label:String,defensive=false):
 var s=fixture(id)
 var b=s.g.battle;var p=s.g.party[0];var a=b.enemy if defensive else p;var d=p if defensive else b.enemy
 var source=R.field_traits(s.data,a,d,s.data.moves[m],b,b.field)
 ck(source.scale==1.0 and source.labels.is_empty(),id+" idle trait has no automatic bonus")
 trigger(b,a if defensive else d,false,condition)
 var response=R.field_traits(s.data,a,d,s.data.moves[m],b,b.field)
 ck(is_equal_approx(float(response.scale),.85 if defensive else 1.15) and response.labels[0].contains(label),id+" explicit conditional modifier")
 var legacy=b.duplicate(true);legacy.field_traits_revision=1
 var newer=R.damage(s.data,a,d,s.data.moves[m],b.field,false,b)
 var older=R.damage(s.data,a,d,s.data.moves[m],b.field,false,legacy)
 ck(not older.has("trait_caption") and newer.has("trait_caption"),id+" revision 1 unchanged")
 ck(newer.amount<=older.amount if defensive else newer.amount>=older.amount,id+" native damage reflects conditional scale")
 var named=b.duplicate(true);named.kind="boss"
 ck(R.field_traits(s.data,a,d,s.data.moves[m],named,b.field).scale==1.0,id+" no change in authored boss")
 # Reverse the sides to confirm the counterpart is equally authoritative.
 var rev=fixture("AWE-016",id);var rb=rev.g.battle;var rp=rev.g.party[0]
 var ra=rp if defensive else rb.enemy;var rd=rb.enemy if defensive else rp
 trigger(rb,ra if defensive else rd,true,condition)
 var both=R.field_traits(rev.data,ra,rd,rev.data.moves[m],rb,rb.field)
 ck(is_equal_approx(float(both.scale),.85 if defensive else 1.15),id+" same rule when opposing side")
func run():
 var s=fixture("AWE-037")
 ck(s.g.battle.field_traits_revision==2,"fresh encounter selects new revision")
 ck(R.field_traits_valid(s.g.battle),"fresh revision valid")
 for id in ["AWE-010","AWE-011","AWE-012"]:verify_species(id,"Strike","mark","REDRAWN OUTLINE",true)
 for id in ["AWE-013","AWE-014","AWE-015"]:verify_species(id,"Hyphal Touch","colonized","COLONY CONTACT")
 for id in ["AWE-022","AWE-023","AWE-024"]:verify_species(id,"Hinge Lock","anchored","CLOSED PASSAGE")
 for id in ["AWE-028","AWE-029","AWE-030"]:verify_species(id,"Umbra Bite","fear","NIGHT HUNT")
 for id in ["AWE-037","AWE-038","AWE-039","AWE-063"]:verify_species(id,"Dead Air","mark","CARRIER LOCK")
 for id in ["AWE-061","AWE-062"]:verify_species(id,"Object Shift","suppression","UNANSWERED CALL")
 # Existing revision 1 trait remains active even after moving to revision 2.
 s=fixture("AWE-016","AWE-038")
 s.g.battle.status.mark=2
 var a=s.g.party[0];var e=s.g.battle.enemy;var m=s.data.moves["Radiant Fracture"]
 var latest=R.damage(s.data,a,e,m,s.g.battle.field,false,s.g.battle)
 var prev=s.g.battle.duplicate(true);prev.field_traits_revision=1
 ck(R.damage(s.data,a,e,m,s.g.battle.field,false,prev)==latest,"existing 0.131 trait stays identical")
 # Use an actual equipped technique to cause the state prerequisite, then
 # execute a real native attack; do not invent growth, damage, or PP.
 s=fixture("AWE-028","AWE-016")
 var p=s.g.party[0];p.equipped_moves=["Umbra Bite"];p.pp["Umbra Bite"]=8
 s.g.battle.enemy.hp=130;s.g.battle.enemy.maxHp=130;s.g.battle.enemy.moves=["Strike"];s.g.battle.enemy.pp={"Strike":10}
 s.g.battle.accuracy_seed=1
 var before=s.move_details("Umbra Bite")
 ck(str(before.get("trait_caption","")).is_empty(),"unafraid target lacks Night Hunt preview")
 var first=s.action("move","Umbra Bite")
 ck(first.get("ok",false) and R.timer(s.g.battle,"fear")>0,"native Umbra Bite actually creates fearful target")
 var d=s.move_details("Umbra Bite")
 ck(str(d.get("trait_caption","")).contains("NIGHT HUNT"),"native inspector explains new conditional damage")
 # Choose deterministic seed for the second committed strike.
 s.g.battle.accuracy_seed=1
 var hit=s.action("move","Umbra Bite")
 ck(hit.get("ok",false) and int(hit.get("player_damage",0))==int(d.damage),"committed damage equals native forecast")
 ck(str(hit.get("tactical_feedback","")).contains("NIGHT HUNT") and int(p.pp["Umbra Bite"])==6,"actual attack explains condition and spends one PP")
 # Use ordinary valid battle for revision save compatibility.
 s=S.new()
 ck(s.load_case("user://01-Alder-trail-roaming-specimen.json"),"earned Alder trail save loads unchanged")
 var wild=s.habitat_point()
 ck(not wild.is_empty(),"ordinary earned roaming creature exists")
 for i in range(100):
  if s.g.battle!=null:break
  var target=s.habitat_point()
  if target.is_empty():break
  if s.nearby(target.id):s.read_field_phenomenon(target.id);s.interact(target.id);break
  var route=s.route(Vector2i(target.x,target.y))
  if route.is_empty() or route.steps.is_empty():break
  var delta=route.steps[0];s.step(delta.x,delta.y)
 ck(s.g.battle!=null and s.g.battle.enemy.id==wild.entity,"earned world contact starts actual native encounter")
 if s.g.battle==null:quit(1);return
 s.g.battle.status.mark=1
 var path="user://entity-field-identities-v2.json"
 ck(s.save_case(path),"normal battle persists revision 2")
 var r=S.new()
 ck(r.load_case(path) and r.g.battle.get("field_traits_revision",0)==2,"revision 2 roundtrip")
 s.g.battle.field_traits_revision=1
 path="user://entity-field-identities-v1.json"
 ck(s.save_case(path),"legacy battle can still save revision 1")
 r=S.new()
 ck(r.load_case(path) and r.g.battle.get("field_traits_revision",0)==1,"revision 1 remains revision 1")
 s.g.battle.field_traits_revision=3
 ck(not s.save_case("user://entity-field-identities-invalid.json"),"unknown future revision rejected")
 print("ENTITY FIELD IDENTITIES ",checks," checks / ",failures," failures")
 quit(int(failures>0))
