extends SceneTree
var failed=0
func _initialize():call_deferred("run")
func ck(ok:bool,msg:String):
 if ok:print("PASS "+msg)
 else:failed+=1;push_error(msg)
func pause(t:float):await create_timer(t).timeout
func snap(name:String):
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  if route.is_empty():return false
  for d in route.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.3)
 var s=main.state
 ck(s.load_case("user://memetic-assembly-before-commit.json"),"earned unsolved Assembly")
 ck(go(s,"chapter2-voice-assembly-test"),"normal native approach to chorus")
 main.start_case();main.reduced_scene_motion=false;await pause(.7)
 var f=main.world.get_node("Objects/MemeticDomainField")
 ck(f.material_pairs.size()==4 and f.material_pairs.all(func(p):return p.closed.visible),"dormant original benches in actual map")
 await snap("01-assembly-before")
 var q=s.chapter2_action("chapter2-voice-assembly-test","memetic_commit","user://assembly-after.json")
 ck(q.get("ok",false),"actual native commitment admits dissent")
 main.refresh_field_objects();await pause(.45)
 ck(f.material_pairs.any(func(p):return p.base_piece.visible and p.pieces.any(func(l):return l.pivot.visible)),"independently articulated membrane layers visible during transition")
 await snap("02-assembly-unfolding")
 await pause(1.2);await snap("03-assembly-after")
 ck(f.material_pairs.all(func(p):return p.open.visible and not p.closed.visible),"settled original transformed seats")
 ck(s.load_case("user://assembly-after.json"),"reload real settled audience")
 main.load_map();await pause(.35)
 f=main.world.get_node("Objects/MemeticDomainField")
 ck(f.material_pairs.all(func(p):return p.open.visible and not p.closed.visible),"committed material form survives re-entry")
 ck(s.load_case("user://memetic-archive-before-seal.json"),"earned unsealed reels")
 ck(go(s,"chapter2-voice-archive-a"),"normal native approach to original reel")
 main.load_map();await pause(.5);f=main.world.get_node("Objects/MemeticDomainField")
 await snap("04-archive-unsealed")
 q=s.chapter2_action("chapter2-voice-archive-a","memetic_seal_tape","user://archive-after-first.json")
 ck(q.get("ok",false),"actual native seal of original reel A")
 main.refresh_field_objects();await pause(1.6)
 ck(f.material_pairs[0].open.visible and not f.material_pairs[0].closed.visible and f.material_pairs[1].closed.visible,"independent physical result after first seal")
 await snap("05-archive-one-sealed")
 ck(go(s,"chapter2-voice-archive-b"),"native walk to second reel")
 main.load_map();await pause(.5)
 f=main.world.get_node("Objects/MemeticDomainField")
 q=s.chapter2_action("chapter2-voice-archive-b","memetic_seal_tape","user://archive-after-second.json")
 ck(q.get("ok",false),"actual native seal of original reel B")
 main.refresh_field_objects();await pause(1.6)
 ck(f.material_pairs.all(func(p):return p.open.visible and not p.closed.visible),"both independent material results")
 await snap("06-archive-both-sealed")
 quit(int(failed>0))
