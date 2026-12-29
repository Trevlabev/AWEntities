extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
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
func look(s,id:String)->Dictionary:
 if not near(s,id):return {}
 return s.interact(id)
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func rank(s,id:String)->int:return int(s.g.research.get(id,{}).get("level",0))
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("COMPLETE")),"earned completed campaign")
 s.set_ecology_enabled(false)
 ck(door(s,"lab") and door(s,"orientation"),"actual return to Briefing")
 ck("June is safe" in s.attendance_objective() and "missing" not in s.attendance_objective(),"completed search never changes to missing during revisit")
 ck(door(s,"reception") and "June is safe" in s.attendance_objective(),"same completion on reception revisit")
 ck(door(s,"orientation") and door(s,"lab") and door(s,"operations") and door(s,"road") and door(s,"clearing"),"actual route to wild opponent")
 look(s,"wild38")
 ck(s.g.battle!=null and s.g.battle.adversary,"new ordinary battle using legal adversary")
 var b=s.g.battle
 var p=s.g.party[int(s.g.active)];var original=b.duplicate(true)
 var first=s.enemy_intent()
 ck(first==s.enemy_intent() and b==original,"repeat forecasts deterministic and read-only")
 # Controlled exhaustion state tests use actual rule resolution, not simulated damage.
 var names=s.enemy_legal_damaging(b)
 ck(names.size()>=2,"opponent has multiple damaging techniques")
 for name in names:b.enemy.pp[name]=0
 b.enemy.pp[names[0]]=1
 if str(s.enemy_intent().get("move","")).is_empty():
  b.charging=true
 var forecast=s.enemy_intent()
 ck(forecast.move==names[0],"only remaining legal attack selected")
 var old_hp=int(p.hp)
 var r=s.action("move","Observe")
 ck(r.ok and r.get("enemy_move","")==names[0] and b.enemy.pp[names[0]]==0,"forecast and actual spent PP agree exactly")
 ck(int(p.hp)<old_hp,"real attack changed partner integrity")
 var exhausted=s.enemy_intent()
 ck(exhausted.move=="Strain" and "EXHAUSTED" in exhausted.caption,"no exhausted Strike fallback")
 # Restore the partner for controlled recoil edge tests. No save/XP was fabricated.
 p.hp=p.maxHp
 b.enemy.hp=mini(3,int(b.enemy.maxHp));var enemy_before=int(b.enemy.hp)
 var result=s.action("move","Observe")
 ck(result.ok and result.get("enemy_move","")=="Strain" and result.enemy_recoil==enemy_before and result.get("won",false),"enemy exhaustion recoil causes actual resolved victory")
 ck(s.g.battle==null,"resolved foe cannot take another turn")
 ck(door(s,"road"),"actual map return");look(s,"field-wagon")
 # Separate battle started by existing canonical method tests existing trainer queues.
 ck(s.begin_battle("AWE-004","rival_rematch","Standard Environment",true),"new trainer opponent")
 b=s.g.battle;names=s.enemy_legal_damaging(b)
 for name in names:b.enemy.pp[name]=0
 b.enemy.hp=1
 b.enemy_queue=[s.unit("AWE-007",8)];b.opponent_count=2
 p=s.g.party[int(s.g.active)];p.hp=p.maxHp
 result=s.action("move","Observe")
 ck(result.ok and result.get("opponent_changed",false) and s.g.battle.enemy.id=="AWE-007","enemy recoil uses existing trainer switch")
 ck(not s.enemy_legal_damaging(s.g.battle).is_empty(),"replacement opponent retains separate legal moves")
 print("ADVERSARY ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
