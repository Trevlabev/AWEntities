extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0;var fails=0
func _initialize():call_deferred("run")
func check(v:bool,msg:String):
 checks+=1
 if v:print("PASS ",msg)
 else:fails+=1;printerr("FAIL ",msg)
func go(s,p:Vector2i)->bool:
 var route=s.route(p)
 if route.is_empty():return false
 for step in route.steps:
  if not s.step(step.x,step.y):return false
 return true
func look(s,id:String)->Dictionary:
 for p in s.map_data().points:
  if p.id==id and go(s,Vector2i(p.x,p.y)):return s.interact(id)
 return {}
func run():
 for east_first in [true,false]:
  var s=S.new()
  check(s.load_case("user://scene-witness-before-rupture.json"),"Genuinely earned prior campaign record restored")
  var first=look(s,"return-radio")
  check(first.get("kind")=="liminalHook","Real radio hook interaction admitted")
  check(s.acknowledge_liminal("hook") and s.g.map=="astral_approach","Actual native hook transitions to Astral")
  var a="astral-approach-east" if east_first else "astral-approach-west"
  var b="astral-approach-west" if east_first else "astral-approach-east"
  var one=look(s,a);print("FIRST ",a," ",one)
  check(not one.get("message","").to_lower().contains("second light") and not one.get("message","").to_lower().contains("both lights") and not one.get("message","").to_lower().contains("both beacons are lit"),"First chosen beacon text never claims second/both")
  check(not s.flag("astralLamps") and s.room_objective().contains("1/2"),"One committed beacon and actual objective 1/2")
  var two=look(s,b);print("SECOND ",b," ",two)
  check(s.flag("astralLamps") and s.flag("astralLampEast") and s.flag("astralLampWest"),"Both native beacons committed")
  check(two.get("message","").to_lower().contains("both beacons"),"Second chosen beacon explicitly reveals crossing readiness")
  check(s.room_objective().contains("bridge the gap"),"Crossing objective follows actual state")
 print("BEACON ORDER ",checks-fails," pass / ",fails," fail");quit(1 if fails else 0)
