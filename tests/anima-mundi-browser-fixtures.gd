extends SceneTree
const State=preload("res://scripts/State.gd")
const I=preload("res://scripts/Interference.gd")
func _initialize():call_deferred("run")
func door(s,target:String)->bool:
 for p in s.map_data().doors:
  if p.to!=target:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y) or s.g.battle!=null:return false
  return s.g.map==target
 return false
func fixture(s,id:String,file:String)->bool:
 var e=I.by_id(id);var r=s.route(I.center(e))
 if r.is_empty():return false
 for step in r.steps:
  var before=s.g.duplicate(true)
  if not s.step(step.x,step.y):return false
  if I.accessible(s,e):
   s.g=before
   if not s.save_case("user://"+file):return false
   print("FIXTURE ",id," ",file," next=",str(step)," position=",str(s.position()));return true
 return false
func run():
 var a=State.new()
 if not a.load_case("user://fabula-optional-complete.json") or not door(a,"road") or not door(a,"motel") or not fixture(a,"INT-04","anima-motel-before.json"):push_error("Motel fixture");quit(1);return
 var b=State.new()
 if not b.load_case("user://fabula-optional-complete.json") or not door(b,"lab") or not fixture(b,"INT-01","anima-lab-before.json"):push_error("Lab fixture");quit(1);return
 var e=I.by_id("INT-01")
 var r=b.route(I.center(e))
 for step in r.steps:
  if not b.step(step.x,step.y):quit(1);return
 if b.interference_step("user://anima-lab-observed.json").get("id","")!="INT-01" or not b.interference_acknowledge("INT-01","user://anima-lab-observed.json") or not door(b,"orientation") or not door(b,"reception") or not fixture(b,"INT-09","anima-reception-before.json"):push_error("Reception fixture");quit(1);return
 quit()
