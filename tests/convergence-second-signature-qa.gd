extends SceneTree
const S=preload("res://scripts/State.gd")
const R=preload("res://scripts/BattleRules.gd")
var passed=0
var failed=0
func ck(ok:bool,msg:String):
 if ok:passed+=1;print("PASS ",msg)
 else:failed+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func fixture(id:String,move:String,foe="AWE-038"):
 var s=S.new()
 ck(s.load_case(OS.get_environment("EXACT")),"load genuine previous campaign record")
 s.g.battle=null;s.set_ecology_enabled(false)
 var p=s.owned_unit(id,16);s.learn(id,1,true);s.g.party=[p];s.g.active=0
 ck(p.moves.has(move),"native learned signature "+move)
 p.equipped_moves=[move]
 ck(s.begin_battle(foe,"wild","Standard Environment",false,13),"new ordinary encounter")
 var b=s.g.battle;b.enemy.moves=["Strike"];b.enemy.pp={};b.accuracy_seed=1
 b.enemy.hp=130;b.enemy.maxHp=130
 return s
func run():
 var s=fixture("AWE-005","Pattern Lock")
 var b=s.g.battle;var p=s.g.party[0]
 ck(s.move_details("Pattern Lock").effect=="mark","Pattern Lock gives mark rather than generic suppression")
 var pp=int(s.move_details("Pattern Lock").pp)
 var r=s.action("move","Pattern Lock")
 ck(r.ok and r.player_damage>0 and int(p.pp["Pattern Lock"])==pp-1,"actual hit and single PP expenditure")
 ck(R.timer(b,"mark")==1 and not b.suppressed,"mark is committed for next damaging move")
 b.erase("convergence_signature_revision")
 ck(s.move_details("Pattern Lock").effect=="suppress","previous suspended encounter preserves effect")
 s=fixture("AWE-022","Hinge Lock");b=s.g.battle;p=s.g.party[0]
 ck(s.move_details("Hinge Lock").effect=="anchor","Hinge Lock previews anchor")
 r=s.action("move","Hinge Lock")
 ck(r.ok and s.encounter_conditions().enemy.get("kind","")=="anchored","native Hinge Lock commits actual anchor")
 ck(s.save_case("user://conv-signature-2.json"),"new revision and condition persist")
 var loaded=S.new()
 ck(loaded.load_case("user://conv-signature-2.json") and loaded.g.battle.get("convergence_signature_revision",0)==2 and loaded.encounter_conditions().enemy.get("kind","")=="anchored","native migration retains anchor and revision")
 s=fixture("AWE-056","False Premise");b=s.g.battle;p=s.g.party[0]
 ck(s.move_details("False Premise").effect=="bonus_guarded","False Premise predicts ward-sensitive damage")
 b.status.enemy_guard=1
 var enhanced=int(s.move_details("False Premise").damage)
 b.erase("convergence_signature_revision")
 var old=int(s.move_details("False Premise").damage)
 ck(enhanced>old,"guarded target receives genuine bonus over legacy preview")
 b.convergence_signature_revision=2
 var before=int(b.enemy.hp)
 r=s.action("move","False Premise")
 ck(r.ok and int(r.player_damage)==enhanced and before-int(b.enemy.hp)==enhanced,"actual damage equals guarded forecast")
 ck(str(r.get("tactical_feedback","")).contains("FALSE PREMISE") or str(r.get("player_tactical_feedback","")).contains("FALSE PREMISE"),"actual feedback explains ward interaction")
 # Enemy parity: guard influences ordinary incoming damage; bonus must be symmetrical.
 s=fixture("AWE-005","Pattern Lock","AWE-056");b=s.g.battle;p=s.g.party[0];b.status.guard=1
 var incoming=int(R.enemy_damage(s.data,b,p,0,"False Premise","attack").amount)
 b.erase("convergence_signature_revision")
 var incoming_legacy=int(R.enemy_damage(s.data,b,p,0,"False Premise","attack").amount)
 ck(incoming>incoming_legacy,"same guarded bonus applies to enemy computation")
 ck(R.technique_effect({"kind":"boss","convergence_signature_revision":2},"False Premise",s.data.moves["False Premise"])=="suppress","authored bosses preserve old mechanism")
 print("CONVERGENCE SECOND SIGNATURE ",passed," passed / ",failed," failed")
 quit(int(failed>0))
