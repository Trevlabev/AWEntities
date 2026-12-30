extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(v:bool,m:String):
 checks+=1
 if v:print("PASS ",m)
 else:fails+=1;push_error(m)
func _initialize():call_deferred("run")
func run():
 var s=State.new();s.choose("AWE-004");s.visit("lab");s.g.x=10;s.g.y=8
 ck(s.interact("training").kind=="battle","ordinary practice")
 for t in ["Observe","Reconcile","Guard"]:s.action("move",t,.1)
 ck(s.action("calibrate","complete").ok,"actual practice complete")
 var heal=s.map_data().points.filter(func(p):return p.id=="heal")[0];s.g.x=heal.x;s.g.y=heal.y+1;s.interact("heal")
 var rival=s.map_data().points.filter(func(p):return p.id=="rival")[0];s.g.x=rival.x;s.g.y=rival.y+1
 ck(s.interact("rival").kind=="battle","actual rival reached")
 ck(s.enemy_intent().kind=="charge","Facet begins with telegraph")
 ck("charge" in s.evaluation_guidance().to_lower() and "guard" in s.evaluation_guidance().to_lower(),"opening lesson explains charging and counter before expecting mark")
 ck(s.action("move","Strike",.1).ok,"strike into charging window")
 ck(s.enemy_intent().kind=="surge","next round actual surge")
 ck(s.action("move","Disrupt",.1).ok,"interrupt actual surge")
 ck(s.action("move","Index Target",.1).ok,"marked setup")
 ck(s.enemy_intent().kind!="ward","supervised marked follow-up has a fair opening")
 ck("Recursive Strike" in s.evaluation_guidance(),"persistent cue explains marked follow-up")
 var before=int(s.g.battle.enemy.hp);var uses=int(s.g.party[0].pp.get("Recursive Strike",8))
 var r=s.action("move","Recursive Strike",.1)
 ck(r.ok and (s.g.battle==null or int(s.g.battle.enemy.hp)<before),"follow-up actual damage")
 ck(int(s.g.party[0].pp.get("Recursive Strike",8))==uses-1,"one spent PP, actual commitment")
 var ordinary=State.new();ordinary.choose("AWE-004");ordinary.visit("lab");ordinary.g.x=10;ordinary.g.y=8
 ordinary.interact("training")
 for t in ["Observe","Reconcile","Guard"]:ordinary.action("move",t,.1)
 ordinary.action("calibrate","complete")
 ordinary.g.x=heal.x;ordinary.g.y=heal.y+1;ordinary.interact("heal")
 ordinary.g.x=rival.x;ordinary.g.y=rival.y+1;ordinary.interact("rival")
 ordinary.action("move","Strike",.1);ordinary.action("move","Disrupt",.1);ordinary.action("move","Strike",.1)
 ck(ordinary.enemy_intent().kind=="ward","without the taught setup Facet still puts up a ward")
 print("INTRO PATTERNED LESSON ",checks," checks / ",fails," failures");quit(1 if fails else 0)
