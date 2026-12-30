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
 var s=State.new()
 s.choose("AWE-004");s.visit("lab");s.g.x=10;s.g.y=8
 ck(s.interact("training").kind=="battle","actual Vale practice starts")
 for t in ["Observe","Reconcile","Guard"]:
  ck(s.action("move",t,.1).ok,"perform "+t)
 ck(s.action("calibrate","complete").ok and s.flag("training"),"complete ordinary practice")
 var hp=int(s.g.party[0].hp);var max_hp=int(s.g.party[0].maxHp)
 ck(hp<max_hp,"practice can leave an injured partner")
 ck(s.room_objective().to_lower().contains("recover") and s.room_objective().to_lower().contains("rhea"),"injured recruit is advised where to recover before evaluation")
 ck(s.g.party[0].hp==hp,"reading advice never heals or changes the partner")
 var recovery=s.map_data().points.filter(func(p):return p.id=="heal")[0]
 s.g.x=recovery.x;s.g.y=recovery.y+1
 s.interact("heal")
 ck(int(s.g.party[0].hp)==max_hp,"actual recovery station restores health")
 ck(not s.room_objective().to_lower().contains("recover") and s.room_objective().to_lower().contains("rhea"),"healthy recruit receives direct evaluation guidance")
 print("RECRUIT RECOVERY ",checks," checks / ",fails," failures");quit(1 if fails else 0)
