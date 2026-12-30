extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func ck(ok:bool,message:String):
 checks+=1
 if ok:print("PASS ",message)
 else:failures+=1;push_error(message)
func _initialize():call_deferred("run")
func run():
 var s=State.new();s.choose("AWE-004");s.visit("lab");s.g.x=10;s.g.y=8
 s.interact("training")
 for t in ["Observe","Reconcile","Guard"]:s.action("move",t,.1)
 s.action("calibrate","complete")
 var heal=s.map_data().points.filter(func(p):return p.id=="heal")[0]
 s.g.x=heal.x;s.g.y=heal.y+1;s.interact("heal")
 var rival=s.map_data().points.filter(func(p):return p.id=="rival")[0]
 s.g.x=rival.x;s.g.y=rival.y+1
 ck(s.interact("rival").kind=="battle","actual evaluation")
 s.action("move","Strike",.1);s.action("move","Disrupt",.1);s.action("move","Index Target",.1)
 var before=s.g.battle.duplicate(true);var guidance=s.evaluation_guidance();var intent=s.enemy_intent()
 ck(before.modern and int(before.status.mark)>0 and "Recursive Strike" in guidance,"actual marked evaluation and advice")
 var path="user://earned-active-evaluation.json"
 ck(s.save_case(path),"save actual marked evaluation")
 var loaded=State.new();ck(loaded.load_case(path),"load previously valid active evaluation")
 ck(loaded.g.battle.modern and loaded.evaluation_guidance()==guidance and loaded.enemy_intent()==intent,"reload retains the same tactical training mode and announced intent")
 ck(loaded.g.battle.status==before.status and loaded.g.battle.turn==before.turn and loaded.g.battle.enemy.hp==before.enemy.hp and loaded.g.party[0].pp==s.g.party[0].pp,"actual status turn HP and PP restored")
 # Repair records already resaved by the prior faulty normalizer while
 # preserving the native initiative marker and all existing combat fields.
 var bad="user://previous-normalizer-evaluation.json"
 loaded.g.battle.modern=false;ck(loaded.save_case(bad),"preserve an otherwise valid prior-normalized active evaluation")
 var recovered=State.new();ck(recovered.load_case(bad) and recovered.g.battle.modern and recovered.evaluation_guidance()==guidance,"recover the tutorial controller from the canonical modern admission marker")
 print("RELOAD EVALUATION ",checks," checks / ",failures," failures");quit(0 if failures==0 else 1)
