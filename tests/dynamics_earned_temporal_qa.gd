extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var fails=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func near(s,id:String)->bool:
 var p=s.field_points().filter(func(x):return x.id==id)
 if p.size()!=1:return false
 var r=s.route(Vector2i(p[0].x,p[0].y))
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return s.nearby(id)
func look(s,id:String)->Dictionary:
 return s.interact(id) if near(s,id) else {}
func run():
 var s=State.new()
 ck(s.load_case(OS.get_environment("EXACT")) and s.g.map=="astral_archive","actual played archive fixture")
 ck(s.set_ecology_enabled(true),"enable existing native habitat ecology")
 # Real walking generates the archive-only single eligible Temporal species.
 var path=[Vector2i(17,8),Vector2i(17,7),Vector2i(18,7),Vector2i(18,8)]
 for i in range(160):
  if s.g.battle!=null:break
  var spawn=s.habitat_point()
  if not spawn.is_empty():
   var dest=Vector2i(spawn.x,spawn.y)
   if s.position().distance_to(dest)<=1:s.interact(str(spawn.id))
   else:
    var r=s.route(dest)
    if not r.is_empty() and not r.steps.is_empty():
     var move=r.steps[0];s.step(move.x,move.y)
  else:
   var target=path[i%path.size()]
   var r=s.route(target)
   if not r.is_empty() and not r.steps.is_empty():
    var move=r.steps[0];s.step(move.x,move.y)
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-049","encounter actual archive Loopling through ecology")
 if s.g.battle==null:quit(1);return
 ck(s.action("move","Observe").ok,"observe repeating echo")
 ck(s.action("move","Reconcile").ok and s.action("move","Reconcile").ok,"establish repeated instant")
 ck(s.bind_chance("Standard")==1.0,"authored relation guarantees Standard anchor")
 var result=s.action("bind","Standard")
 ck(result.get("bound",false),"actual successful Standard binding")
 var i=s.g.party.find_custom(func(p):return p.id=="AWE-049")
 ck(i>=0,"owned real Loopling")
 if i<0:quit(1);return
 var p=s.g.party[i]
 ck(int(p.level)==8 and p.moves.has("Deferred Impact") and p.moves.has("Chronal Shelter"),"real level-eight specimen has Temporal learned techniques")
 for name in ["Deferred Impact","Chronal Shelter"]:
  if not s.equipped_techniques(p).has(name):
   var replace=s.equipped_techniques(p).filter(func(n):return n not in ["Deferred Impact","Chronal Shelter"])
   ck(not replace.is_empty() and s.equip_technique(i,false,name,replace[0],"user://temporal-earned.json").ok,"equip actual learned "+name)
 ck(s.set_field_lead(i),"choose real Loopling as field lead")
 s.set_ecology_enabled(false)
 look(s,"archive-wild109")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-109","walk into genuine archive encounter")
 if s.g.battle==null:quit(1);return
 ck(s.save_case("user://temporal-browser.json"),"actual earned browser fixture")
 var b=s.g.battle;var hp=int(b.enemy.hp);var expected=int(s.move_details("Deferred Impact").damage)
 result=s.action("move","Deferred Impact")
 ck(result.ok and result.player_damage==0 and int(b.enemy.hp)==hp and s.encounter_deferred().enemy.hp==expected,"actual field move schedules known amount")
 ck(s.save_case("user://temporal-earned-pending.json"),"save real scheduled event")
 var resumed=State.new();ck(resumed.load_case("user://temporal-earned-pending.json"),"restore real scheduled event")
 if resumed.g.battle==null:quit(1);return
 s=resumed;b=s.g.battle
 result=s.action("move","Guard")
 ck(result.ok and int(result.get("enemy_deferred_damage",0))==mini(hp,expected),"actual next-round delayed hit")
 print("EARNED TEMPORAL ",checks," checks / ",fails," failures")
 quit(1 if fails else 0)
