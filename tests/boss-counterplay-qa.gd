extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,what:String):
 checks+=1
 if ok:print("PASS ",what)
 else:failures+=1;push_error(what)
func _initialize():call_deferred("run")
func encounter(kind:String,starter="AWE-004")->S:
 var s=S.new()
 var file={"boss":"return-carrier-field","astral_guardian":"return-tribunal-guardian","dark_guardian":"return-platform-prepared"}[kind]
 var folder=OS.get_environment("AWE_106_FIXTURES")
 assert(s.load_case(folder+"/"+file+"-"+starter+".json"))
 var result=s.start_carrier_combat() if kind=="boss" else s.start_tribunal_battle() if kind=="astral_guardian" else s.resolve_dark("confront")
 ck(result.get("kind")=="battle" and s.g.battle.kind==kind,"actual story-authorized admission "+kind)
 return s
func read_counter(s:S,counter:String,kind:String):
 var b=s.g.battle;var plan=s.enemy_intent()
 ck(plan.kind==kind and plan.get("counter","")==counter,"visible "+counter+" counter announced before commitment")
 var base=s.move_details("Strike").damage
 var result=s.action("move",counter)
 ck(result.ok and result.get("boss_opening",false) and b.get("boss_opening",false),"correct procedure produces actual damage opening")
 ck(not result.get("enemy_damage",0)>0 and S.Rules.timer(b,"enemy_guard")==0,"procedure blocks the announced hazard")
 var forecast=s.move_details("Strike").damage
 ck(forecast>base,"follow-up damage forecast increases")
 ck(s.save_case("user://opening-suspend.json"),"save actual opening")
 var restored=S.new();ck(restored.load_case("user://opening-suspend.json") and restored.g.battle.get("boss_opening",false) and restored.move_details("Strike").damage==forecast,"opening and exact forecast survive save/reload")
 var prior=int(b.enemy.hp);var hit=s.action("move","Strike")
 ck(hit.ok and hit.get("player_damage",0)==mini(prior,forecast),"actual damage matches opening preview")
 ck(not b.get("boss_opening",false),"one damaging action consumes opening")
func run():
 var s=encounter("boss")
 ck(s.g.battle.get("boss_tactics",false),"new encounters explicitly opt into revised mechanics")
 read_counter(s,"Scan Field","ward")
 s=encounter("boss")
 var b=s.g.battle
 ck(s.encounter_profiles.boss.phaseAt==0.5,"legacy threshold untouched")
 b.enemy.hp=roundi(b.enemy.maxHp*.55)
 var hit=s.action("move","Strike")
 ck(not hit.get("phase_shift",false) and s.g.battle.phase==1,"new carrier does not discard half the first form's health")
 b.enemy.hp=1
 hit=s.action("move","Strike")
 ck(hit.get("reborn",false) and b.phase==2 and not b.get("boss_opening",false),"phase transition still happens once and clears opening")
 s=encounter("astral_guardian")
 read_counter(s,"Observe","ward")
 s=encounter("dark_guardian")
 b=s.g.battle
 ck(s.enemy_intent().kind=="reframe","station announces false departure")
 var failed=s.action("move","Guard")
 ck(failed.get("enemy_action","")=="reframe" and S.Rules.timer(b,"player_fear")>0,"ignoring false departure causes real combat penalty")
 s=encounter("dark_guardian")
 read_counter(s,"Observe","reframe")
 s=encounter("boss")
 b=s.g.battle
 b.erase("boss_tactics");b.erase("boss_opening")
 b.enemy.hp=roundi(b.enemy.maxHp*.55)
 hit=s.action("move","Strike")
 ck(hit.get("reborn",false) and not b.get("boss_tactics",false) and b.enemy.hp==42,"legacy suspended carrier retains old threshold and second health reserve")
 print("BOSS COUNTERPLAY ",checks," checks ",failures," failures")
 quit(1 if failures else 0)
