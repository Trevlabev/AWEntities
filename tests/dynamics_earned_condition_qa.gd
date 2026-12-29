extends SceneTree
const State=preload("res://scripts/State.gd")
var failures=0;var checks=0
func ck(v:bool,m:String):
 if v:checks+=1;print("PASS ",m)
 else:failures+=1;push_error(m)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func look(s,id:String)->Dictionary:
 var a=s.field_points().filter(func(p):return p.id==id)
 if a.is_empty() or not go(s,Vector2i(a[0].x,a[0].y)):return {}
 return s.interact(id)
func door(s,dest:String)->bool:
 var a=s.map_data().doors.filter(func(d):return d.to==dest)
 return not a.is_empty() and go(s,Vector2i(a[0].x,a[0].y)) and s.g.map==dest
func fight(s,id:String)->bool:
 var result=look(s,id)
 if s.g.battle==null:return false
 for i in range(15):
  if s.g.battle==null:break
  var moves=s.battle_techniques(s.g.party[int(s.g.active)]).filter(func(n):return s.move_details(n).allowed and s.data.moves[n].power>0)
  if moves.is_empty():return false
  moves.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
  result=s.action("move",moves[0])
 return result.get("won",false)
func run():
 var s=State.new();ck(s.load_case(OS.get_environment("EXACT")),"load earned Episode Zero journey")
 s.set_ecology_enabled(false)
 ck(door(s,"road"),"walk to actual road")
 var entry=look(s,"wild13");ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-013","actual Sporelet field encounter")
 if s.g.battle==null:quit(1);return
 ck(s.action("move","Scan Field").ok,"trace actual colony")
 var acquisition=s.action("bind","Material",0.0)
 ck(acquisition.get("bound",false),"bind colony through established relation")
 var i=s.g.party.find_custom(func(p):return p.id=="AWE-013")
 if i<0:quit(1);return
 var p=s.g.party[i];ck(not p.moves.has("Spore Bloom"),"new specimen starts with ordinary learned list")
 ck(s.set_xp_share(true),"enable existing experience sharing")
 # Victories are normal actions with real field encounters; no direct XP edits.
 for id in ["wild28","wild37"]:
  ck(fight(s,id),"actual road victory "+id)
  print("GROWTH ",p.level," / ",p.xp)
 ck(door(s,"clearing"),"walk into clearing")
 for id in ["wild38","wild14"]:
  ck(fight(s,id),"actual clearing victory "+id)
  print("GROWTH ",p.level," / ",p.xp)
 ck(p.moves.has("Spore Bloom") and p.level>=6,"earned new Mold technique through real field victories")
 if not p.moves.has("Spore Bloom"):quit(1);return
 var prev=s.equipped_techniques(p)
 ck(s.equip_technique(i,false,"Spore Bloom",prev[0],"user://mold-earned.json").ok,"equip learned Spore Bloom through existing loadout")
 ck(s.set_field_lead(i),"make actual Sporelet field lead")
 # Return by normal doors; existing recovery point rather than granting XP or HP.
 ck(door(s,"road") and door(s,"operations") and door(s,"lab"),"walk back to Directorate")
 ck(look(s,"heal").get("ok",false) or s.g.party[0].hp==s.g.party[0].maxHp,"recover at lab")
 ck(door(s,"operations") and door(s,"road") and door(s,"clearing"),"return to the clearing")
 var w=look(s,"wild37")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-037","actual fresh clearing encounter")
 if s.g.battle==null:quit(1);return
 ck(s.save_case("user://mold-browser.json"),"genuine earned browser fixture")
 var b=s.g.battle;var r=s.action("move","Spore Bloom")
 ck(r.ok and s.encounter_conditions().get("enemy",{}).get("kind","")=="colonized","actual earned move establishes colonization")
 r=s.action("move","Guard")
 ck(r.ok and r.get("enemy_condition_damage",0)>0,"actual subsequent round pays the condition damage")
 print("EARNED CONDITION ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
