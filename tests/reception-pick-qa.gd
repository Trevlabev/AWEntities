extends SceneTree
const State=preload("res://scripts/State.gd")
func _initialize():call_deferred("run")
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=State.new();app.state.set_ecology_enabled(false)
 var r=app.state.route(Vector2i(7,5))
 for d in r.steps:app.state.step(d.x,d.y)
 app.state.interact("register");app.state.register_recruit("Pointer QA")
 app.state.save_case("user://mail-pointer-reload.json")
 var reloaded=State.new();assert(reloaded.load_case("user://mail-pointer-reload.json"));app.state=reloaded
 app.reduced_scene_motion=true
 app.start_case();app.set_process(false);await process_frame
 var objects=app.world.get_node("Objects")
 var mail=objects.get_node("Point_story-quality-misdirected-mail") as Sprite2D
 var npc=objects.get_node("Point_personnel-staff-one") as Sprite2D
 print("MAIL:",mail.position," bounds:",mail.get_rect()," NPC:",npc.position," bounds:",npc.get_rect())
 var good=0;var unrelated=0;var total=0;var hits={}
 var b=mail.get_rect()
 for y in range(1,13):
  for x in range(1,13):
   var local=b.position+b.size*Vector2(float(x)/13,float(y)/13)
   if not mail.is_pixel_opaque(local):continue
   total+=1
   var pick=app.field_pick_cell(mail.to_global(local))
   if pick==Vector2i(2,4):good+=1
   else:
    unrelated+=1
    hits[str(pick)]=int(hits.get(str(pick),0))+1
 print("MAIL POINTER: ",good,"/",total," exact accepted; ",unrelated," unrelated cells; ",hits)
 for a in app.find_children("*","AudioStreamPlayer",true,false):a.stop()
 app.queue_free();await process_frame
 quit(0 if total>0 and good==total else 1)
