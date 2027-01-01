extends SceneTree
var failures=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func snap(name:String):
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func pause(t:float):await create_timer(t).timeout
func route_door(s,to:String)->bool:
 for d in s.map_data().doors:
  if d.to!=to or not s.door_open(d):continue
  var route=s.route(Vector2i(d.x,d.y))
  if route.is_empty():return false
  for step in route.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func run():
 var main=load("res://scenes/Main.tscn").instantiate()
 root.add_child(main)
 await pause(.3)
 var s=main.state
 ck(s.load_case("user://locus-earned.json"),"actual Main loads earned connected save")
 s.set_ecology_enabled(false)
 for m in ["relay_interior","relay06_threshold","relay_assembly"]:ck(route_door(s,m),"connected return "+m)
 main.start_case()
 await pause(.6)
 var id="wild-memetic-applause"
 var actor=main.world.get_node("Objects").get_node_or_null("Point_"+id)
 ck(actor!=null and actor.visible and actor.texture!=null,"art drawn in native environment")
 var p=s.field_points().filter(func(q):return q.id==id)[0]
 for step in s.route(Vector2i(p.x,p.y)).steps:s.step(step.x,step.y)
 main.load_map()
 await pause(.8)
 await snap("01-audience-field")
 ck(main.play_entity_voice("AWE-130","observe"),"original vocal observation stream plays")
 ck(s.read_field_phenomenon(id).get("ok",false),"observe specimen")
 var response=s.interact(id)
 ck(response.kind=="battle","native encounter committed")
 main.show_battle()
 await pause(1.0)
 ck(s.g.battle!=null and s.g.battle.enemy.id=="AWE-130" and main.enemy_view.texture!=null,"actual battle front art drawn")
 await snap("02-audience-battle")
 ck(main.play_entity_voice("AWE-130","signature"),"original vocal signature stream plays")
 var tech=s.battle_techniques(s.g.party[int(s.g.active)]).filter(func(n):return s.move_details(n).get("allowed",false) and int(s.data.moves[n].power)>0)
 if not tech.is_empty():
  var b=main.battle_layer.find_child("Quick_"+str(tech[0]).validate_node_name(),true,false)
  ck(b!=null and not b.disabled,"actual selectable technique")
  if b!=null and not b.disabled:b.pressed.emit();await pause(2.0)
 await snap("03-battle-action")
 quit(int(failures>0))
