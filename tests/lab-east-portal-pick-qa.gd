extends SceneTree
const State=preload("res://scripts/State.gd")
const Staff=preload("res://scripts/DirectorateStaff.gd")
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 var s=State.new();assert(s.load_case("user://post-training-authentic.json") and s.flag("rival"));app.state=s
 app.reduced_scene_motion=true;app.start_case();app.set_process(false);await process_frame
 var objects=app.world.get_node("Objects")
 var doors=objects.get_children().filter(func(n):return n is Sprite2D and n.has_meta("portal") and n.get_meta("portal").to=="operations")
 if doors.size()!=1:print("Unexpected east door sprites ",doors.size());quit(1);return
 var door=doors[0] as Sprite2D;var npc=objects.get_node("Point_maintenance-staff-two") as Sprite2D
 print("EAST PORTAL ",door.position," station ",npc.position)
 var good=0;var unrelated=0;var total=0;var hits={}
 var b=door.get_rect()
 for y in range(1,17):
  for x in range(1,17):
   var local=b.position+b.size*Vector2(float(x)/17,float(y)/17)
   if not door.is_pixel_opaque(local):continue
   total+=1
   var pick=app.field_pick_cell(door.to_global(local))
   if pick==Vector2i(18,6):good+=1
   else:unrelated+=1;hits[str(pick)]=int(hits.get(str(pick),0))+1
 print("LAB PORTAL POINTER: ",good,"/",total," exact accepted; ",unrelated," unrelated cells; ",hits)
 var d=s.map_data().doors.filter(func(x):return x.to=="operations")[0]
 var r=s.route(Vector2i(d.x,d.y));var ok=not r.is_empty()
 for step in r.steps:ok=ok and s.step(step.x,step.y)
 print("Native route to operations ",ok and s.g.map=="operations")
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 quit(0 if total>0 and good==total and ok else 1)
