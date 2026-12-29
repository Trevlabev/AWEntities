extends SceneTree
const State=preload("res://scripts/State.gd")
var passes=0;var failures=0
func ck(v:bool,m:String):
 if v:passes+=1;print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func near(s,id:String)->bool:
 var a=s.field_points().filter(func(p):return p.id==id)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y))
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("EXACT")),"actual completed prior save");s.set_ecology_enabled(false)
 ck(door(s,"lab") and near(s,"rival"),"walk to actual Rhea")
 ck(s.interact("rival").kind=="rivalRematch" and s.begin_rival_rematch(),"canonical optional rematch admitted")
 var b=s.g.battle;var before=b.duplicate(true);var plan=s.enemy_intent()
 ck(plan.kind!="switch" and b==before,"healthy initial enemy doesn't switch, forecast is read-only")
 # Controlled low-health edge fixture; actual voluntary switch via action().
 var active=b.enemy
 active.hp=mini(10,floori(float(active.maxHp)*.2))
 var spent=active.moves.filter(func(n):return s.data.moves.get(n,{}).get("power",0)>0)[0]
 active.pp[spent]=1
 var initial=active.duplicate(true)
 var replacement=b.enemy_queue[0].id
 plan=s.enemy_intent()
 ck(plan.kind=="switch" and plan.target_index==0 and replacement!=active.id,"forecast identifies available healthy reserve")
 var r=s.action("move","Observe")
 ck(r.ok and r.get("voluntary_switch",false) and b.enemy.id==replacement,"actual voluntary switch")
 ck(b.enemy_queue[0]==initial and b.opponent_index==0 and b.defeated.is_empty() and b.opponent_count==2,"preserved withdrawn HP PP and party order; no fake victory")
 ck(b.last_switch_turn==b.turn and s.enemy_intent().kind!="switch","switch cooldown prevents immediate oscillation")
 ck(s.save_case("user://rival-voluntary-switch.json"),"active rematch serializes after voluntary retreat")
 var t=State.new();ck(t.load_case("user://rival-voluntary-switch.json"),"restore exact switched battle")
 s=t;b=s.g.battle
 ck(b.enemy.id==replacement and b.enemy_queue[0].id==initial.id and b.enemy_queue[0].hp==initial.hp and b.enemy_queue[0].pp[spent]==1 and b.opponent_index==0,"restored reserve HP and spent PP unchanged")
 b.enemy.hp=1
 var moves=s.battle_techniques(s.g.party[int(s.g.active)]).filter(func(n):return s.move_details(n).allowed and s.data.moves[n].get("power",0)>0)
 ck(not moves.is_empty(),"legal actual damaging move")
 r=s.action("move",moves[0])
 ck(r.ok and r.get("opponent_changed",false) and not r.get("voluntary_switch",false) and b.enemy.id==initial.id and b.enemy.hp==initial.hp and b.enemy.pp[spent]==1 and b.opponent_index==1,"forced replacement uses withdrawn partner's original health and PP")
 ck(b.defeated.size()==1 and b.defeated[0]==replacement,"only defeated creature counts")
 print("SWITCH ",passes," checks / ",failures," failures")
 quit(1 if failures else 0)
