extends SceneTree
var fails=0
func ck(ok:bool,what:String):
 if ok:print("PASS "+what)
 else:fails+=1;push_error(what)
func _initialize():
 call_deferred("run")
func drain(m):
 for i in range(50):
  if not m.modal or not m.panel_done.is_valid():break
  m.advance_page();await process_frame
func walk(m,id:String):
 var s=m.state
 for p in s.field_points():
  if p.id!=id:continue
  var route=s.route(Vector2i(p.x,p.y))
  print("ROUTE ",id," ",route.keys())
  for move in route.get("steps",[]):s.step(move.x,move.y)
  m.load_map();await process_frame;return s.nearby(id)
 return false
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 var s=load("res://scripts/State.gd").new()
 if not s.load_case("user://return-dark-exit.json"):quit(2);return
 m.state=s;m.start_case();await process_frame;m.reduced_scene_motion=true
 m.commit_return_transition("dark")
 for i in range(100):
  if not m.field_transitioning:break
  await create_timer(.03).timeout
 ck(s.g.map=="operations" and s.g.returnSpine.dark_exit,"exiting platform commits real Operations destination")
 for pt in s.field_points():
  if pt.id in ["return-june","rhea-closing"]:print("POINT ",pt," route ",s.route(Vector2i(pt.x,pt.y)))
 ck(s.nearby("return-june"),"arrival directly beside June")
 ck(not s.flag("darkReunited"),"reunion not committed before arrival dialogue")
 await drain(m)
 ck(s.flag("darkReunited"),"arriving naturally triggers native reunion without extra menu")
 ck(not m.modal,"reunion ends in field")
 ck(s.room_objective().contains("debrief"),"clear debrief objective after reunion")
 print("POSITION ",s.position()," rhea ",s.nearby("rhea-closing"))
 ck(await walk(m,"rhea-closing"),"reachable Rhea for debrief")
 m.handle(s.interact("rhea-closing"));await process_frame
 await drain(m)
 ck(s.g.liminalChapter.debrief,"joint debrief acknowledged")
 ck(s.room_objective().contains("case board"),"future record objective")
 ck(await walk(m,"story-caseboard"),"reachable case board")
 m.interact_world("story-caseboard");await process_frame
 ck(s.g.returnSpine.future,"future return entry committed")
 ck(m.layer.name=="EpisodeReturnRecord","actual printed return entry")
 m.layer.get_node("ReadEpisodeEntry").pressed.emit();await process_frame
 await drain(m)
 ck(m.layer.name=="EpisodeZeroConclusion","actual prologue summary preserves continuation option")
 m.layer.get_node("ContinueAfterEpisode").pressed.emit();await process_frame
 ck(s.g.interference.committed.has("INT-10"),"post-credit crisis committed by actual Continue action")
 await drain(m)
 ck(s.g.ordinaryHours.phase=="collecting","crisis hands directly to Chapter I opening")
 ck(s.g.interference.pending.is_empty(),"crisis witness acknowledged without stranding continuation")
 for a in m.find_children("*","AudioStreamPlayer",true,false):a.stop()
 m.queue_free();await process_frame;print("CONTINUITY FAILURES ",fails);quit(1 if fails else 0)
