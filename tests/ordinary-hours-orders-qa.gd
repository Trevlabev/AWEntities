extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:failures+=1;push_error(msg)
func target(s,id:String)->bool:
 var maps=["reception","orientation","lab","operations"]
 var spec=State.OrdinaryHours.STATIONS.filter(func(p):return p.id==id)
 if spec.is_empty():return false
 var end=maps.find(spec[0].map);var at=maps.find(s.g.map)
 while at!=end:
  at+=1 if at<end else -1
  var doors=s.map_data().doors.filter(func(d):return d.to==maps[at])
  if doors.is_empty():return false
  var r=s.route(Vector2i(doors[0].x,doors[0].y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  if s.g.map!=maps[at]:return false
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var path="user://ordinary-permutation-qa.json"
 for order in [["transfer","plan","access"],["transfer","access","plan"],["plan","transfer","access"],["plan","access","transfer"],["access","plan","transfer"],["access","transfer","plan"]]:
  var s=State.new()
  var ok=s.load_case("user://fabula-optional-complete.json") and target(s,"ordinary-start") and s.ordinary_hours_action("ordinary-start","start",path).ok
  for rec in order:
   if not ok:break
   var id="ordinary-"+rec
   ok=target(s,id) and s.ordinary_hours_action(id,"inspect",path).ok and s.ordinary_hours_action(id,State.OrdinaryHours.CLASSIFICATION[rec],path).ok
  ck(ok and s.g.ordinaryHours.phase=="ready","all physical records accepted in order "+", ".join(order))
  var restored=State.new()
  ck(restored.load_case(path) and restored.g.ordinaryHours.classified.size()==3,"classification receipts survive save/reload")
 var b=State.new()
 ck(b.load_case("user://ordinary-panel-before.json"),"earned controlled fixture")
 ck(target(b,"ordinary-panel") and b.ordinary_hours_action("ordinary-panel","test",path).ok and target(b,"ordinary-manifestation") and b.ordinary_hours_action("ordinary-manifestation","battle",path).ok,"actual authored case battle")
 # Explicit synthetic edge setup only: both allies enter battle at one HP.
 # From there the existing resolver performs real opponent turns and actual loss.
 for u in b.g.party:u.hp=1
 var lost=false
 for i in range(30):
  if b.g.battle==null:break
  var p=b.g.party[int(b.g.active)]
  var choices=b.battle_techniques(p).filter(func(n):return b.move_details(n).allowed and int(b.data.moves[n].get("power",0))==0)
  var r={}
  if not choices.is_empty():r=b.action("move",choices[0])
  else:
   var other=b.g.party.find_custom(func(u):return u.hp>0 and u.specimen_id!=p.specimen_id)
   if other>=0:r=b.action("switch",str(other))
   else:
    var attacks=b.battle_techniques(p).filter(func(n):return b.move_details(n).allowed)
    attacks.sort_custom(func(x,y):return b.move_details(x).get("damage",0)<b.move_details(y).get("damage",0))
    if attacks.is_empty():break
    r=b.action("move",attacks[0])
  if r.get("lost",false):lost=true;break
 ck(lost and b.g.battle==null and b.g.ordinaryHours.phase=="controlled" and not b.g.ordinaryHours.return_verified and b.g.ordinaryHours.classified.size()==3,"actual loss resolver on low-HP edge setup preserves evidence and resets test")
 if lost:
  ck(b.save_case(path),"recovered controlled phase persists")
 print("ORDINARY HOURS ORDERS ",checks," checks / ",failures," failures");quit(1 if failures else 0)
