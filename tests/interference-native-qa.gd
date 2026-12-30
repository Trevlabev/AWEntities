extends SceneTree
const State=preload("res://scripts/State.gd")
const I=preload("res://scripts/Interference.gd")
var failures=0
var checks=0
func _initialize():call_deferred("run")
func ck(good:bool,msg:String):
 checks+=1
 if not good:failures+=1;push_error(msg)
 else:print("PASS ",msg)
func door(s,target:String)->bool:
 for d in s.map_data().doors:
  if d.to!=target:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==target
 return false
func approach(s,e:Dictionary)->bool:
 for pos in [I.center(e),I.center(e)+Vector2i.LEFT,I.center(e)+Vector2i.RIGHT,I.center(e)+Vector2i.DOWN,I.center(e)+Vector2i.UP]:
  if s.position()==pos and I.accessible(s,e):return true
  var r=s.route(pos)
  if r.is_empty():continue
  var ok=true
  for d in r.steps:
   if not s.step(d.x,d.y) or s.g.battle!=null:ok=false;break
  if ok and I.accessible(s,e):return true
 return false
func event(s,id:String,path:String)->bool:
 var e=I.by_id(id)
 ck(s.g.map==e.map,"arrived "+id)
 if not approach(s,e):ck(false,"accessible "+id+" at "+str(s.position()));return false
 var before=s.g.duplicate(true)
 ck(s.interference_step("user://nonexistent/fail.json").is_empty() and s.g==before,"failed commit rolls back "+id)
 var result=s.interference_step(path)
 ck(result.get("id","")==id,"native move commits "+id)
 if result.is_empty():return false
 var after=s.g.duplicate(true);before.erase("interference");after.erase("interference");before.erase("conduit");after.erase("conduit")
 ck(before==after,"no native mechanics mutation "+id)
 var reopened=State.new()
 ck(reopened.load_case(path) and reopened.g.interference.pending==[id],"pending survives reload "+id)
 ck(I.pages(reopened,e).size()>0,"native character response "+id)
 ck(reopened.interference_step(path).is_empty(),"pending cannot duplicate "+id)
 ck(s.interference_acknowledge(id,path),"witness acknowledged "+id)
 ck(s.interference_step(path).is_empty(),"acknowledged cannot duplicate "+id)
 ck(I.valid(s.g),"ledger valid "+id)
 return true
func run():
 var s=State.new()
 ck(I.valid(s.g) and I.choose(s).is_empty(),"fresh save valid and gated")
 var path="user://interference-qa.json"
 ck(s.load_case("user://fabula-optional-complete.json"),"earned pre-interference save loads")
 if not I.gate(s.g,I.by_id("INT-02")):ck(false,"episode gate");quit(1);return
 ck(event(s,"INT-02",path),"operations")
 ck(door(s,"lab"),"operations to lab")
 ck(event(s,"INT-01",path),"lab")
 ck(door(s,"operations"),"return from lab")
 ck(door(s,"road"),"operations to road")
 ck(event(s,"INT-05",path),"road")
 ck(door(s,"motel"),"road to motel")
 ck(event(s,"INT-04",path),"motel")
 ck(door(s,"hall"),"motel to corridor")
 ck(event(s,"INT-03",path),"hall")
 ck(door(s,"motel") and door(s,"road"),"return to road")
 ck(door(s,"clearing"),"road to clearing")
 ck(event(s,"INT-06",path),"clearing")
 var a=State.new()
 ck(a.load_case("user://alder-witness-before.json"),"earned orchard fixture loads")
 if a.g.map=="alder_habitat":ck(event(a,"INT-08",path),"orchard");ck(door(a,"alder_town"),"orchard to town")
 ck(event(a,"INT-07",path),"town")
 print("INTERFERENCE QA ",checks," checks, ",failures," failed")
 quit(1 if failures else 0)
