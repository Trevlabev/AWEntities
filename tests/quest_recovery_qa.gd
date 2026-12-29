extends SceneTree
const State=preload("res://scripts/State.gd")
var n=0
var fail=0
func ck(v:bool,msg:String):
 n+=1
 if v:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for direction in route.steps:
  if not s.step(direction.x,direction.y):return false
  if s.g.battle!=null:return false
 return true
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to==to:return go(s,Vector2i(d.x,d.y)) and s.g.map==to
 return false
func look(s,id:String)->Dictionary:
 for p in s.field_points():
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func walk(s,places:Array)->bool:
 for map_id in places:
  if not door(s,map_id):return false
 return true
func attack(s)->bool:
 for i in range(60):
  if s.g.battle==null:return true
  var p=s.g.party[int(s.g.active)]
  var options=p.moves.filter(func(name):return s.data.moves[name].get("power",0)>0 and int(p.pp.get(name,s.data.moves[name].get("pp",99)))>0)
  if options.is_empty():return false
  options.sort_custom(func(a,b):return s.move_details(a).damage>s.move_details(b).damage)
  if not s.action("move",options[0]).get("ok",false):return false
 return false
func new_spawn(s,species:String)->Dictionary:
 if not s.set_ecology_enabled(true):return {}
 # Ordinary movement; no manually invented encounters or region state.
 var index=0
 for i in range(240):
  var point=s.habitat_point()
  if not point.is_empty() and point.entity==species:return point
  var options=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
  for j in range(4):
   var delta=options[(index+j)%4];var dest=s.position()+delta
   if s.valid_cell(dest,s.map_data()) and s.point_at(dest).is_empty() and s.door_at(dest).is_empty():
    s.step(delta.x,delta.y);break
  index=(index+1)%4
  if s.g.battle!=null:
   if s.g.battle.enemy.id==species:return {"contact":true,"entity":species}
   if not s.action("retreat").get("ok",false):return {}
 return {}
func run():
 var filename=OS.get_environment("AWE_FULL_FIXTURE")
 # Case contact / original site / recovery location are all actual mapped paths.
 var cases=[
  ["goodIntentions",["road","motel","office"],["motel","hall","thirteen"],"wild125",["hall","motel","office"],"AWE-125","Dimensional",["Guard","Reconcile"]],
  ["unfinished",["road","motel","hall","service"],["hall"],"wild22",["service"],"AWE-022","Dimensional",["Observe"]],
  ["audience",["road","motel","hall","service"],[],"wild63",[],"AWE-063","",["Observe","Scan Field","Disrupt"]],
  ["carrier",["road","clearing","relay"],[],"wild39",[],"AWE-039","",["Observe","Scan Field","Disrupt"]],
  ["waterline",["road","motel","office","reservoir"],[],"wild15",[],"AWE-015","",["Observe","Scan Field"]],
  ["unwritten",["road","motel","hall","service","archive"],[],"wild24",[],"AWE-024","",["Observe","Scan Field"]]
 ]
 var only=OS.get_environment("CASE_ID")
 for row in cases:
  if not only.is_empty() and row[0]!=only:continue
  var s=State.new();var fixture=OS.get_environment("AWE_PRE_DARK_FIXTURE") if row[0]=="carrier" else filename
  ck(s.load_case(fixture),"actual earned campaign record "+row[0]);s.set_ecology_enabled(false)
  ck(look(s,"heal").get("kind","")=="dialogue","actual replenishment at Directorate")
  var path=row[1] if row[0]!="carrier" else ["road","clearing","relay"]
  ck(walk(s,path),"walk to real optional contact "+row[0])
  ck(not look(s,"quest-"+row[0]).is_empty(),"accept named case")
  ck(s.quest_status(row[0])=="active","accepted case not ready")
  ck(walk(s,row[2]),"walk to original site")
  var old_site=str(s.g.map)+":"+row[3]
  ck(look(s,row[3]).get("kind","")=="battle","original physical encounter")
  ck(attack(s) and s.g.fieldPopulation.resolved.get(old_site)=="defeated","original individual actually defeated")
  if not s.g.fieldPopulation.resolved.has(old_site):continue
  ck(not s.field_points().any(func(p):return p.id==row[3]),"defeated static individual remains absent")
  ck(s.quest_status(row[0])=="active","missing proof does not falsely file case")
  ck(walk(s,row[4]),"walk to matching recovery habitat")
  ck(s.active_habitat_profile(s.g.map).entries.any(func(e):return e.species==row[5]),"new individual eligible after real defeat")
  ck(s.quest_details(row[0]).recovery.contains("another individual"),"journal explains exact recovery")
  # Recover party at a real shelter when available (relay). No fabricated HP.
  if s.g.map=="relay":look(s,"heal")
  var point=new_spawn(s,row[5])
  ck(not point.is_empty(),"real seeded movement produced new manifestation")
  if point.is_empty():continue
  if not point.get("contact",false):
   # Stop the optional ecology walk and directly approach the current individual;
   # the same native contact path is used by pointer/keyboard.
   for attempts in range(30):
    var live=s.habitat_point()
    if live.is_empty() or s.g.battle!=null:break
    var route=s.route(Vector2i(live.x,live.y))
    if route.is_empty():break
    if route.steps.is_empty():
     s.interact(live.id);break
    var d=route.steps[0];s.step(d.x,d.y)
  ck(s.g.battle!=null and s.g.battle.enemy.id==row[5] and s.g.battle.has("habitat_spawn"),"genuine independent roaming encounter")
  if s.g.battle==null:continue
  var serial=s.g.battle.habitat_spawn.serial
  ck(s.save_case("user://case-"+row[0]+"-pending.json"),"pending recovery encounter saves")
  var restored=State.new();ck(restored.load_case("user://case-"+row[0]+"-pending.json") and restored.g.battle.habitat_spawn.serial==serial,"retry encounter restores")
  s=restored
  for command in row[7]:
   if s.g.battle==null:break
   ck(s.action("move",command).get("ok",false),"actual recovery proof "+command)
  if not str(row[6]).is_empty() and s.g.battle!=null:
   ck(s.bind_chance(row[6])>0,"informed binding offered")
   ck(s.action("bind",row[6],0.0).get("bound",false),"new individual voluntarily bound")
  elif s.g.battle!=null:
   ck(s.action("retreat").get("ok",false),"research without forced combat completion")
  ck(s.quest_status(row[0])=="ready","real corrected proof enables filing")
  if s.quest_status(row[0])=="ready":
   var cr=s.g.credits;ck(not look(s,"quest-"+row[0]).is_empty(),"actual case contact accepts resolution")
   ck(s.quest_status(row[0])=="complete" and s.g.credits>cr,"one-time completed case")
   ck(s.active_habitat_profile(s.g.map).entries.all(func(e):return e.get("recovery_case","")!=row[0]),"no extra recovery spawning after resolution")
 print("CASE RECOVERY ",n," checks ",fail," failures")
 quit(1 if fail else 0)
