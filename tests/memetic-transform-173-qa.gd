extends SceneTree
const S=preload("res://scripts/State.gd")
const F=preload("res://scripts/MemeticDomainField.gd")
var n=0;var bad=0
func ck(ok:bool,label:String):
 n+=1
 if ok:print("PASS ",label)
 else:bad+=1;push_error(label)
func _initialize():call_deferred("run")
func door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to!=to or not s.door_open(d):continue
  var p=s.route(Vector2i(d.x,d.y))
  if p.is_empty():return false
  for step in p.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func run():
 var s=S.new();ck(s.load_case("user://locus-earned.json"),"genuine expanded campaign record")
 s.set_ecology_enabled(false)
 for m in ["relay_interior","relay06_threshold","relay_assembly"]:ck(door(s,m),"native return "+m)
 var world=load("res://scenes/Map_relay_assembly.tscn").instantiate();root.add_child(world)
 var f=F.new();world.get_node("Objects").add_child(f);f.configure(world,s,true)
 ck(f.get("material_pairs") is Array and f.material_pairs.size()==4,"four physical audience objects")
 if f.get("material_pairs")==null:quit(1);return
 ck(f.material_pairs.all(func(p):return p.open.visible and not p.closed.visible),"earned dissenting testimony restores transformed seats")
 var saved=s.g.observations.duplicate()
 # Pure renderer qualification: simulate missing presentation receipts in
 # this disposable in-memory state, never write or mutate canonical saves.
 s.g.observations.erase("memetic_commit_assembly")
 f.refresh()
 ck(f.material_pairs.all(func(p):return p.closed.visible and not p.open.visible),"unsolved visually dormant in reduced-motion")
 s.g.observations=saved;f.refresh()
 ck(f.material_pairs.all(func(p):return p.open.visible and not p.closed.visible),"reloaded committed visual state")
 ck(s.g.observations==saved,"presentation does not alter authority")
 world.queue_free()
 for m in ["relay_chamber","relay_archive"]:ck(door(s,m),"native return "+m)
 world=load("res://scenes/Map_relay_archive.tscn").instantiate();root.add_child(world)
 f=F.new();world.get_node("Objects").add_child(f);f.configure(world,s,true)
 ck(f.material_pairs.size()==2,"two independent mnemonic cabinets")
 ck(f.material_pairs.all(func(p):return p.open.visible and not p.closed.visible),"both original records retain committed form")
 saved=s.g.observations.duplicate()
 s.g.observations.erase("memetic_commit_archive")
 var trials=S.DeadAirChapter.Domain.trial_keys(f.row)
 s.g.observations.erase(trials[1]);f.refresh()
 ck(f.material_pairs[0].open.visible and f.material_pairs[1].closed.visible,"only first sealed record transforms")
 s.g.observations.erase(trials[0]);f.refresh()
 ck(f.material_pairs.all(func(p):return p.closed.visible),"two unsealed cabinets stay dormant")
 s.g.observations=saved;f.refresh()
 ck(f.material_pairs.all(func(p):return p.open.visible),"committed state restored")
 ck(s.g.observations==saved,"renderer remains read-only")
 print("MEMETIC TRANSFORMS ",n-bad,"/",n);quit(int(bad>0))
