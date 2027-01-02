extends SceneTree
const D=preload("res://scripts/MemeticDomain.gd")
var checks=0
var fails=0
func ck(ok:bool,s:String):
 checks+=1
 if ok:print("PASS ",s)
 else:fails+=1;printerr("FAIL ",s)
func _initialize():call_deferred("run")
func pause(x:float):await create_timer(x).timeout
func reach(s,id:String)->bool:
 for p in s.field_points():
  if p.id==id:
   var route=s.route(Vector2i(int(p.x),int(p.y)))
   if route.is_empty():return false
   for step in route.steps:
    if not s.step(step.x,step.y):return false
   return s.nearby(id)
 return false
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await pause(.2)
 ck(m.state.load_case("user://tactility-audience-before.json"),"earned actual pre-observation audience")
 m.reduced_scene_motion=false;m.start_case();await pause(.2)
 var row=D.spec_for_map(m.state.g.map)
 var f=m.world.find_child("MemeticDomainField",true,false)
 ck(f!=null and f.audience_marks==[false,false],"original four closed chairs, no native receipts")
 if f==null:quit(1);return
 var old=f.material_pairs.map(func(p):return p.closed.position)
 m.commit_alder_case(row.points[0],"memetic_read");await pause(.1)
 ck(f.audience_marks==[true,false] and f.audience_motion!=null and f.audience_motion.is_valid(),"actual lone witness receipt triggers independent motion")
 ck(f.material_pairs[1].closed.position.distance_to(old[1])>3.0,"lone chair physically turns, not a particle")
 await pause(.75)
 ck(absf(f.material_pairs[1].closed.rotation-.055)<.001,"lone chair settles outward")
 m.close_panel();ck(reach(m.state,row.points[1]),"reach surrounding chorus with legal steps")
 m.commit_alder_case(row.points[1],"memetic_read");await pause(.1)
 ck(f.audience_marks==[true,true] and f.audience_motion!=null and f.audience_motion.is_valid(),"actual chorus receipt triggers group motion")
 await pause(.8);ck(absf(f.material_pairs[1].closed.rotation-.055)<.001,"lone witness remains different")
 ck(m.state.save_case("user://tactility-audience-read.json"),"native observations save")
 m.close_panel();m.reduced_scene_motion=true;m.state.load_case("user://tactility-audience-read.json");m.start_case();await pause(.25)
 f=m.world.find_child("MemeticDomainField",true,false)
 ck(f!=null and f.audience_marks==[true,true] and absf(f.material_pairs[1].closed.rotation-.055)<.001,"reduced-motion reload reconstructs same pose without animation")
 print("AUDIENCE MOTION ",checks-fails,"/",checks);quit(int(fails>0))
