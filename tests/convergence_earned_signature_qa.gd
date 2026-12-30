extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0;var failures=0
func ck(ok:bool,msg:String):
 if ok:checks+=1;print("PASS ",msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return true
func door(s,to:String)->bool:
 var d=s.map_data().doors.filter(func(p):return p.to==to)
 return not d.is_empty() and go(s,Vector2i(d[0].x,d[0].y)) and s.g.map==to
func look(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func run():
 seed(20261230)
 var s=State.new()
 ck(s.load_case(OS.get_environment("EXACT")) and s.g.map=="operations","load earned complete Episode Zero route")
 s.set_ecology_enabled(false)
 ck(door(s,"road") and door(s,"clearing"),"walk actual access road to woodland habitat")
 ck(s.set_ecology_enabled(true),"enable native habitat ecology")
 # No fabricated spawn or acquisition: naturally generate a candidate and
 # approach visible moving ecology. Retreat from other manifestations.
 var loop=[]
 for y in range(14,19):
  for x in range(8,14):
   var cell=Vector2i(x,y)
   if s.valid_cell(cell,s.map_data()) and not s.route(cell).is_empty():loop.append(cell)
 print("ROUTES ",loop," START ",s.position())
 if loop.is_empty():quit(1);return
 for n in range(600):
  if s.g.battle!=null:
   if s.g.battle.enemy.id=="AWE-034":break
   print("OTHER ENCOUNTER ",s.g.battle.enemy.id)
   for round_index in range(12):
    if s.g.battle==null:break
    var moves=s.battle_techniques(s.g.party[int(s.g.active)]).filter(func(m):return s.move_details(m).allowed and s.data.moves[m].power>0)
    if moves.is_empty():break
    moves.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
    s.action("move",moves[0])
   if s.g.battle!=null:s.action("retreat")
  var spawn=s.habitat_point()
  if not spawn.is_empty():
   var dest=Vector2i(spawn.x,spawn.y)
   if s.position().distance_to(dest)<=1:s.interact(str(spawn.id))
   else:
    var r=s.route(dest)
    if not r.is_empty() and not r.steps.is_empty():var d=r.steps[0];s.step(d.x,d.y)
  else:
   var r=s.route(loop[n%loop.size()])
   if not r.is_empty() and not r.steps.is_empty():var d=r.steps[0];s.step(d.x,d.y)
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-034","encounter naturally generated Drowseed")
 if s.g.battle==null or s.g.battle.enemy.id!="AWE-034":quit(1);return
 ck(s.action("move","Observe").ok and s.action("move","Reconcile").ok and s.action("move","Guard").ok,"settle its real authored dream rhythm")
 ck(s.bind_chance("Standard")==1.0,"legitimate relation guarantees Standard anchor")
 var captured=s.action("bind","Standard")
 ck(captured.get("bound",false),"bind actual Drowseed without fighting it")
 var index=s.g.party.find_custom(func(p):return p.id=="AWE-034")
 if index<0:quit(1);return
 var p=s.g.party[index]
 ck(p.moves.has("Drowsing Pollen"),"actual acquired specimen knows revised signature")
 var prev=s.equipped_techniques(p)
 if not prev.has("Drowsing Pollen"):
  ck(s.equip_technique(index,false,"Drowsing Pollen",prev[0],"user://convergence-earned-dream.json").ok,"equip acquired signature")
 ck(s.set_field_lead(index),"make actual acquired specimen field lead")
 s.set_ecology_enabled(false)
 look(s,"wild38")
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-038","walk to existing ordinary Interferret encounter")
 if s.g.battle==null:quit(1);return
 ck(s.move_details("Drowsing Pollen").effect=="drowse","new encounter exposes actual Drowsing Pollen effect")
 ck(s.save_case("user://convergence-earned-dream-browser.json"),"save earned UI fixture")
 var result=s.action("move","Drowsing Pollen")
 ck(result.ok and int(result.get("player_damage",0))>0 and (result.get("enemy_action","")=="drowsing" or s.encounter_conditions().enemy.get("kind","")=="drowsing"),"actual earned Drowsing Pollen damages and drowses")
 print("CONVERGENCE EARNED ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
