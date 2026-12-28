extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var s=State.new()
 var p=s.map_data().points.filter(func(a):return a.id=="register")[0]
 var route=s.route(Vector2i(p.x,p.y))
 for d in route.steps:
  if not s.step(d.x,d.y):quit(1);return
 var f=FileAccess.open(OS.get_environment("AWE_CREATOR_FIXTURE"),FileAccess.WRITE);f.store_buffer(s.portable_record());f.close()
 print("Actual reception movement to registration, no registration or appearance committed.");quit()
