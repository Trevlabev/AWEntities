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
 if s.g.party[0].id=="AWE-028" and s.g.active==0 and s.g.party[1].hp>0:
  if not s.action("switch","1").ok:return false
 if id=="wild13":s.action("move","Scan Field")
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
 ck(door(s,"lab"),"walk to laboratory for normal recovery")
 look(s,"heal")
 ck(s.g.party[0].hp==s.g.party[0].maxHp,"existing recovery restores fainted starter")
 ck(door(s,"operations") and door(s,"road"),"walk to actual road")
 var entry=look(s,"wild28");ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-028","actual Wispup field encounter")
 if s.g.battle==null:quit(1);return
 ck(s.action("move","Guard").ok,"establish actual appeasement")
 var acquisition=s.action("bind","Standard",0.0)
 ck(acquisition.get("bound",false),"bind Wispup through established relation")
 var i=s.g.party.find_custom(func(p):return p.id=="AWE-028")
 if i<0:quit(1);return
 var p=s.g.party[i];ck(not p.moves.has("Blind Interval"),"new specimen starts with ordinary learned list")
 ck(s.set_xp_share(true),"enable existing experience sharing")
 ck(s.set_field_lead(i),"Wispup participates in training encounters before switching")
 # Victories are normal actions with real field encounters; no direct XP edits.
 for id in ["wild13","wild37"]:
  ck(fight(s,id),"actual road victory "+id)
  print("GROWTH ",p.level," / ",p.xp)
 ck(door(s,"clearing"),"walk into clearing")
 for id in ["wild38","wild14"]:
  ck(fight(s,id),"actual clearing victory "+id)
  print("GROWTH ",p.level," / ",p.xp)
 ck(door(s,"road") and door(s,"operations") and door(s,"lab"),"walk back for normal recovery")
 look(s,"heal")
 ck(door(s,"operations") and door(s,"road") and door(s,"clearing") and door(s,"relay"),"walk to remaining field sites")
 for id in ["wild38","wild39"]:
  ck(fight(s,id),"actual relay victory "+id)
  print("GROWTH ",p.level," / ",p.xp)
 ck(p.moves.has("Blind Interval") and p.level>=7,"earned new Darkness technique through real field victories")
 if not p.moves.has("Blind Interval"):quit(1);return
 i=s.g.party.find_custom(func(u):return u.id=="AWE-028")
 var prev=s.equipped_techniques(p)
 ck(s.equip_technique(i,false,"Blind Interval",prev[0],"user://darkness-earned.json").ok,"equip learned Blind Interval through existing loadout")
 ck(s.set_field_lead(i),"make actual Wispup field lead")
 # Return by normal doors; existing recovery point rather than granting XP or HP.
 ck(door(s,"clearing") and door(s,"road") and door(s,"operations") and door(s,"lab"),"walk back to Directorate")
 ck(look(s,"heal").get("ok",false) or s.g.party[0].hp==s.g.party[0].maxHp,"recover at lab")
 ck(door(s,"operations") and door(s,"road") and door(s,"clearing"),"return to the clearing")
 var w=look(s,"wild37")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-037","actual fresh clearing encounter")
 if s.g.battle==null:quit(1);return
 ck(s.save_case("user://darkness-browser.json"),"genuine earned browser fixture")
 var b=s.g.battle;var r=s.action("move","Blind Interval")
 ck(r.ok and s.encounter_conditions().get("enemy",{}).get("kind","")=="disoriented","actual learned move establishes disorientation")
 ck(State.Rules.attack_accuracy({"power":10},s.encounter_conditions().enemy)==80,"actual enemy accuracy reduced to 80 percent")
 r=s.action("move","Guard")
 ck(r.ok and s.encounter_conditions().enemy.get("remaining",0)==1,"actual subsequent round ages disorientation")
 print("EARNED CONDITION ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
