extends SceneTree
const S=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var s=S.new()
 if not s.load_case("user://150-before-binding-AWE-004.json") or not s.choose("AWE-004"):quit(1);return
 var target=Vector2i(10,9);var route=s.route(target)
 if route.is_empty():quit(1);return
 for d in route.steps:
  if not s.step(d.x,d.y):quit(1);return
 if not s.nearby("training") or not s.save_case("user://150-before-vale-lesson.json"):quit(1);return
 print("Earned before-Vale lesson fixture with actual Motif/Facet/Whisplet assignments");quit()
