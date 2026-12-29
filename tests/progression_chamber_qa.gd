extends SceneTree
var n=0
var fail=0
func ck(ok:bool,msg:String):
 n+=1
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=true
 ck(m.state.load_case(OS.get_environment("AWE_OBSOLETE_FIXTURE")),"actual public 0.49 save inside obsolete chamber loads")
 var s=m.state;m.start_case();await process_frame
 ck(s.g.map=="expedition" and s.causal_return(),"restore exact old location, no forced relocation")
 ck(s.room_objective().contains("Leave south"),"clear actionable return direction")
 for id in ["realm-astral","realm-dark","realm-return-desk","realm-june-return"]:
  ck(not s.point_available(id),"obsolete non-authoritative point disabled "+id)
  ck(not m.world.get_node("Objects/Point_"+id).visible,"obsolete apparatus hidden "+id)
 var dressing=m.world.get_node("FloorDetails/ArtDirection")
 for child in dressing.get_children():
  if child is Sprite2D and str(child.name).begins_with("Dressing_"):ck(child.texture.resource_path.ends_with("detail-bureau-server-bank.png"),"actual rendered cabinet replacement "+str(child.name))
 var door=s.map_data().doors.filter(func(d):return d.to=="operations")[0]
 var route=s.route(Vector2i(door.x,door.y));ck(not route.is_empty(),"native exit remains reachable")
 for step in route.steps:ck(s.step(step.x,step.y),"committed exit walk")
 ck(s.g.map=="operations","leave old chamber safely")
 m.load_map();await process_frame
 door=s.map_data().doors.filter(func(d):return d.to=="expedition")[0]
 ck(not s.door_open(door) and s.route(Vector2i(door.x,door.y)).is_empty(),"new causal campaign cannot enter obsolete chamber")
 ck(s.point_available("deploy"),"normal operations remain functional")
 ck(s.save_case("user://after-chamber-exit.json"),"save restored campaign after leaving chamber")
 m.queue_free();await process_frame
 print("CHAMBER ",n," checks ",fail," failures");quit(1 if fail else 0)
