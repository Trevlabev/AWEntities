extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var level=0
 for kind in ["boss","astral_guardian","dark_guardian"]:
  var s=State.new();s.choose("AWE-004")
  var p=State.Bosses.PROFILES[kind]
  ck(s.begin_battle(p.id,kind,"Astral Plane" if kind=="astral_guardian" else "Broadcast Interference",true),"actual boss encounter initializes "+kind)
  var b=s.g.battle;ck(b.enemy.level>level and b.enemy.hp==p.hp and b.phase_cap==2,"increasing chapter level and first health reserve")
  level=int(b.enemy.level)
  b.enemy.hp=1
  var r=s.action("move","Strike")
  ck(r.get("reborn",false) and r.get("phase_shift",false) and s.g.battle!=null and b.phase==2 and b.enemy.level==p.reborn_level and b.enemy.hp==p.reborn_hp,"single real reconstitution "+kind)
  ck(b.enemy.hp==b.enemy.maxHp and not r.get("won",false),"new form commits before any reward")
  ck(not State.Bosses.intent(s.data,b).is_empty(),"distinct explicit phase pattern")
  b.enemy.hp=1
  r=s.action("move","Strike")
  ck(r.get("won",false) and s.g.battle==null,"second defeat completes once")
  ck(not s.action("move","Strike").get("ok",false),"duplicate resolution blocked")
 print("BOSS ESCALATION ",checks," checks ",failures," failures");quit(1 if failures else 0)
