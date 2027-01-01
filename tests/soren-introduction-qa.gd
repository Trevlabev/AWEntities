extends SceneTree
const Events=preload("res://scripts/Interference.gd")
var checks=0
var failures=0
class Witness:
 var g={"interference": {"committed": {}}, "deadAirChapter":{"relay":{"route":"quiet"}}, "observations":[]}
 func field_points()->Array:return []
 func point_available(_id:String)->bool:return false
func ck(ok:bool,label:String):
 checks+=1
 if ok:print("PASS ",label)
 else:failures+=1;push_error(label)
func _initialize():
 var w=Witness.new()
 var event=Events.by_id("INT-13")
 ck(Events.pages(w,event).is_empty(),"Soren cannot appear before native witness commitment")
 w.g.interference.committed[event.id]={"first":true}
 var before=w.g.duplicate(true)
 var pages=Events.pages(w,event)
 var soren=pages.filter(func(p):return p.get("role","")=="soren")
 ck(soren.size()==3,"three staged Soren responses")
 for p in soren:
  ck(p.speaker=="DR. SOREN / COMMS","remote identity")
  var path="res://assets/cinematic/portraits/expressions/soren-"+str(p.expression)+".webp"
  ck(ResourceLoader.exists(path),"authored expression "+str(p.expression))
 ck(pages.any(func(p):return p.get("role","")=="june" and str(p.text).contains("person somewhere else")),"June articulates human risk")
 ck(pages.any(func(p):return p.get("crisis_sequence","")=="relay_return"),"existing crisis sequence preserved")
 ck(w.g==before,"presentation never mutates campaign state")
 var other=Events.by_id("INT-10")
 w.g.interference.committed[other.id]={"first":true}
 ck(not Events.pages(w,other).any(func(p):return p.get("role","")=="soren"),"prologue mystery preserved")
 print("SOREN QA ",checks," checks / ",failures," failed")
 quit(1 if failures else 0)
