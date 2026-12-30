extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if not ok:failures+=1;push_error(msg)
 else:print("PASS ",msg)
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(int(p.x),int(p.y)))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func ground(s,map:String)->bool:
 var maps=["reception","orientation","lab","operations"]
 var current=maps.find(s.g.map);var dest=maps.find(map)
 if current<0 or dest<0:return false
 while current!=dest:
  current+=1 if dest>current else -1
  if not door(s,maps[current]):return false
 return true
func act(s,id:String,action:String,path:String)->bool:
 var def=State.OrdinaryHours.STATIONS.filter(func(p):return p.id==id)
 if def.size()!=1 or not ground(s,def[0].map) or not go(s,id):ck(false,"reach "+id);return false
 var r=s.ordinary_hours_action(id,action,path)
 ck(r.get("ok",false),"ordinary "+id+" / "+action+" "+str(r.get("message","")))
 return r.get("ok",false)
func prepare(s,path:String,order:Array)->bool:
 if not act(s,"ordinary-start","start",path):return false
 for record in order:
  var id="ordinary-"+record
  if not act(s,id,"inspect",path):return false
  var before=s.g.duplicate(true)
  var wrong=State.OrdinaryHours.CLASSIFICATION[record]
  wrong="geometry" if wrong!="geometry" else "acceptance"
  ck(not s.ordinary_hours_action(id,wrong,path).get("ok",false) and s.g==before,"incorrect classification remains non-destructive")
  if not act(s,id,State.OrdinaryHours.CLASSIFICATION[record],path):return false
 ck(s.g.ordinaryHours.phase=="ready","all independent records classified")
 if not act(s,"ordinary-lab","control",path):return false
 ck(ground(s,"orientation") and go(s,"ordinary-panel"),"reach disputed panel")
 ck(not s.ordinary_hours_action("ordinary-panel","test",path).get("ok",false),"disputed test without consent and marker blocked")
 if not act(s,"ordinary-employee","consent",path):return false
 if not act(s,"ordinary-marker","marker",path):return false
 if not ground(s,"orientation") or not go(s,"ordinary-panel"):return false
 ck(s.save_case("user://ordinary-panel-before.json"),"earned pre-test panel fixture")
 if not act(s,"ordinary-panel","test",path):return false
 return s.g.ordinaryHours.phase=="manifested"
func run():
 var s=State.new()
 ck(s.g.ordinaryHours.phase=="idle" and not State.OrdinaryHours.gate(s.g) and not s.field_points().any(func(p):return str(p.id).begins_with("ordinary-")),"fresh case has no post-episode leaks")
 var fixture="user://fabula-optional-complete.json"
 if not s.load_case(fixture):ck(false,"load earned Episode Zero fixture");quit(1);return
 ck(State.OrdinaryHours.gate(s.g) and s.g.ordinaryHours.phase=="idle","actual earned episode gates Ordinary Hours without fabricated receipts")
 var path="user://ordinary-hours-test.json"
 if not prepare(s,path,["transfer","plan","access"]):quit(1);return
 ck(s.save_case(path),"manifested state saved")
 var a=State.new();ck(a.load_case(path) and a.g.ordinaryHours.phase=="manifested","manifested state survives reload")
 ck(not a.ordinary_hours_action("ordinary-manifestation","separate",path).get("ok",false),"cannot separate without physical badge and observation")
 if not act(a,"ordinary-employee","separate_badge",path):quit(1);return
 if not act(a,"ordinary-manifestation","observe",path):quit(1);return
 if not act(a,"ordinary-manifestation","separate",path):quit(1);return
 ck(a.g.ordinaryHours.resolution=="separation","peaceful resolution persisted")
 var money=int(a.g.credits)
 ck(ground(a,"reception") and go(a,"ordinary-personnel") and a.save_case("user://ordinary-resolution-before.json"),"earned temporary assignment fixture")
 if not act(a,"ordinary-personnel","close",path):quit(1);return
 ck(a.g.ordinaryHours.phase=="closed" and a.g.ordinaryHours.reassigned and a.g.credits==money+15,"employee reassigned + reward once")
 var closed=a.g.duplicate(true);ck(not a.ordinary_hours_action("ordinary-personnel","close",path).get("ok",false) and a.g==closed,"no duplicate close or reward")
 var stored=State.new();ck(stored.load_case(path) and stored.g.ordinaryHours.phase=="closed","closed save roundtrip")
 # Authentic original case fixture, alternate inspection order and battle route.
 var b=State.new();ck(b.load_case(fixture),"original completed case independently recovered")
 if not prepare(b,path,["access","plan","transfer"]):quit(1);return
 if not act(b,"ordinary-manifestation","battle",path):quit(1);return
 ck(b.g.battle!=null and b.g.battle.enemy.id==State.OrdinaryHours.SPECIES and b.g.battle.ordinary_hours,"actual canonical Threshold encounter")
 var mid=State.new();ck(mid.load_case(path) and mid.g.battle!=null and mid.g.battle.ordinary_hours,"battle save/reload restores native encounter")
 ck(b.action("retreat").ok and b.g.ordinaryHours.phase=="controlled" and not b.g.ordinaryHours.return_verified and not b.g.ordinaryHours.consent,"retreat clears transient test")
 if not act(b,"ordinary-marker","marker",path) or not act(b,"ordinary-employee","consent",path) or not act(b,"ordinary-panel","test",path) or not act(b,"ordinary-manifestation","battle",path):quit(1);return
 for i in range(45):
  if b.g.battle==null:break
  var p=b.g.party[int(b.g.active)]
  var opts=b.battle_techniques(p).filter(func(n):return b.data.moves[n].get("power",0)>0 and b.move_details(n).allowed)
  if opts.is_empty():break
  opts.sort_custom(func(x,y):return b.move_details(x).damage>b.move_details(y).damage)
  var r=b.action("move",opts[0])
  if not r.get("ok",false):break
 ck(b.g.battle==null and b.g.ordinaryHours.phase=="resolved" and b.g.ordinaryHours.resolution=="encounter","actual battle victory resolves same case")
 if b.g.ordinaryHours.phase=="resolved":
  act(b,"ordinary-personnel","close",path)
  ck(b.g.ordinaryHours.phase=="closed","battle route closes same human outcome")
 print("ORDINARY HOURS ",checks," checks / ",failures," failures")
 quit(1 if failures else 0)
