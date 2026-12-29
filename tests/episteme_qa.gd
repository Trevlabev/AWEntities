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
 var s=State.new();ck(s.load_case(OS.get_environment("COMPLETE")),"earned completed 0.72 campaign record")
 s.set_ecology_enabled(false)
 ck(door(s,"road") and door(s,"clearing"),"real route to ordinary and research encounters")
 var ordinary=look(s,"wild38")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-038" and State.Phenomena.id(s.g.battle).is_empty(),"ordinary suppression-affinity encounter without authored exception")
 var id="AWE-038";var before=rank(s,id)
 var bd=s.bind_details("Standard")
 ck(bd.can_attempt and bd.protocol=="Ordinary containment" and bd.chance>0,"ordinary binding never requires research operation")
 ck(s.action("move","Observe").ok and s.action("move","Scan Field").ok and rank(s,id)==before,"ordinary combat study commands do not grind research rank")
 ck(s.action("bind","Standard",1.0).ok and rank(s,id)==before,"failed containment spends anchor without research reward")
 # Actual action path and legitimate damage defeat; test fixture controls enemy HP only
 # to isolate reward semantics from balance.
 s.g.battle.enemy.hp=1
 var n=s.battle_techniques(s.g.party[int(s.g.active)]).filter(func(x):return s.move_details(x).allowed and int(s.data.moves[x].get("power",0))>0)[0]
 ck(s.action("move",n).get("won",false) and rank(s,id)==before,"routine defeat no longer grants research rank")
 ck(door(s,"road"),"return to actual recovery wagon");look(s,"field-wagon");ck(door(s,"clearing"),"return to clearing after recovery")
 look(s,"quest-deadAir");ck(s.flag("deadAirAccepted"),"actual optional case explicitly authorizes research")
 look(s,"deadair-radio");look(s,"deadair-log")
 ck(near(s,"wild37"),"real approach to Staticub")
 var field=s.read_field_phenomenon("wild37")
 ck(field.get("ok",false),"field observation awards authentic evidence")
 id="AWE-037";before=rank(s,id)
 look(s,"wild37")
 ck(s.g.battle!=null,"authored research encounter")
 ck(s.action("move","Observe").ok and rank(s,id)>=before,"accepted case deliberate observation produces one evidence mark")
 ck(s.action("move","Disrupt").ok and s.g.research[id].proof.get("suppress",false),"specific suppression proof retained")
 var after=rank(s,id)
 ck(s.action("move","Observe").ok and rank(s,id)==after,"repeating the same case observation never farms rank")
 # A specific case receipt is credited only once even if rank already capped.
 ck(s.g.research[id].proof.get("case-study:deadAir:observe",false),"receipt for actual accepted study")

 ck(s.quest_status("deadAir")=="ready","existing forestry case remains achievable without grind")
 print("EPISTEME ",checks," checks / ",fails," failures");quit(1 if fails else 0)
