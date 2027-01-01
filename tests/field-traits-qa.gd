extends SceneTree
const S=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var checks:=0
var failures:=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;printerr("FAIL "+msg)
func _initialize():call_deferred("run")
func fixture(id:String,enemy:String,field:String="Standard Environment"):
 var s=S.new()
 s.set_ecology_enabled(false)
 s.g.party=[s.owned_unit(id,16)];s.g.active=0
 s.begin_battle(enemy,"wild",field,false,12)
 return s
func compare(s,m:String,expect_up:bool,caption:String,enemy_attack:bool=false):
 var b=s.g.battle
 var p=s.g.party[0]
 var a=b.enemy if enemy_attack else p
 var d=p if enemy_attack else b.enemy
 var old=b.duplicate(true);old.erase("field_traits_revision")
 var x=R.damage(s.data,a,d,s.data.moves[m],b.field,false,b)
 var y=R.damage(s.data,a,d,s.data.moves[m],b.field,false,old)
 ck(x.amount>y.amount if expect_up else x.amount<y.amount,caption+" changes actual damage against old encounter")
 ck(str(x.get("trait_caption","")).contains(caption),caption+" has explicit calculation feedback")
 ck(not y.has("trait_caption"),caption+" preserved legacy battle")
 var boss=b.duplicate(true);boss.kind="boss"
 var z=R.damage(s.data,a,d,s.data.moves[m],b.field,false,boss)
 ck(z.amount==y.amount and not z.has("trait_caption"),caption+" does not alter authored boss")
func run():
 var s=fixture("AWE-016","AWE-038")
 ck(s.g.battle.get("field_traits_revision",0)==2,"new ordinary battle explicitly admits current trait rules")
 s.g.battle.status.mark=1
 compare(s,"Radiant Fracture",true,"ADVANCE GLIMPSE")
 s=fixture("AWE-109","AWE-001");s.g.battle.status.mark=1
 compare(s,"Mimetic Pulse",false,"INDIRECT OBSERVATION",true)
 s=fixture("AWE-043","AWE-013")
 compare(s,"Cryptid Rush",true,"PREMATURE TRACE")
 s=fixture("AWE-083","AWE-085")
 compare(s,"Prism Ray",false,"LIGHT EATER",true)
 s=fixture("AWE-019","AWE-037")
 compare(s,"Mimetic Pulse",false,"QUIET MANTLE",true)
 s=fixture("AWE-034","AWE-038")
 s.g.battle.conditions.major["enemy:"+str(s.g.battle.enemy.combat_id)]={"kind":"fractured","remaining":2,"applied_turn":0}
 compare(s,"Reverie Thread",true,"REVERIE MANTLE")
 s=fixture("AWE-081","AWE-038")
 s.g.battle.status.suppression=1
 compare(s,"Mimetic Pulse",true,"COUNTERPOINT")
 s=fixture("AWE-099","AWE-038","Broadcast Interference")
 compare(s,"Mimetic Pulse",false,"SIGNAL FILTRATION",true)
 # Actual learned move, forecast, committed damage, PP, and feedback.
 s=fixture("AWE-016","AWE-038")
 s.g.battle.status.mark=1;s.g.battle.enemy.hp=130;s.g.battle.enemy.maxHp=130;s.g.battle.enemy.moves=["Strike"];s.g.battle.enemy.pp={"Strike":10}
 var p=s.g.party[0]
 ck(p.moves.has("Radiant Fracture"),"real Light technique learned at appropriate level")
 p.equipped_moves=["Radiant Fracture"];p.pp["Radiant Fracture"]=5
 var forecast=s.move_details("Radiant Fracture")
 ck(str(forecast.get("trait_caption","")).contains("ADVANCE GLIMPSE"),"technique inspector receives genuine trait forecast")
 s.g.battle.accuracy_seed=1
 var result=s.action("move","Radiant Fracture")
 ck(result.get("ok",false) and int(result.get("player_damage",0))==int(forecast.damage),"actual committed damage equals forecast")
 ck(str(result.get("tactical_feedback","")).contains("ADVANCE GLIMPSE"),"actual hit explains the trait")
 ck(p.pp.get("Radiant Fracture",0)==4,"trait does not consume additional PP")
 print("FIELD TRAITS ",checks," checks / ",failures," failures")
 quit(int(failures>0))
