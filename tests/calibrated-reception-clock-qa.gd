extends SceneTree
var fails=0
var count=0
func _initialize():call_deferred("run")
func ck(ok,msg):
 count+=1
 if ok:print("PASS ",msg)
 else:fails+=1;printerr("FAIL ",msg)
func walk_near(app,id)->bool:
 var found=app.state.field_points().filter(func(p):return p.id==id)
 if found.is_empty():return false
 var pt=Vector2i(found[0].x,found[0].y)
 for d in [Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP]:
  var route=app.state.route(pt+d)
  if route.is_empty():continue
  for step in route.steps:await app.do_step(step)
  if app.state.nearby(id):return true
 return app.state.nearby(id)
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=down;w._gui_input(e)
func move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func run():
 var overlay=OS.get_environment("AWE_PUZZLE_OVERLAY")
 if not overlay.is_empty() and not ProjectSettings.load_resource_pack(overlay,true):quit(1);return
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 while app.puzzle_pipeline_preparing:await process_frame
 # New case from actual default State constructor; no fabricated flags/teleports.
 app.state=load("res://scripts/State.gd").new();app.start_case();app.cancel_cast_intro();await process_frame
 ck(app.state.g.map=="reception" and not app.state.flag("register"),"fresh native case reaches reception before registration")
 ck(await walk_near(app,"register"),"actual movement to Mercer")
 var registered=app.state.register_recruit("QA Recruit")
 ck(registered.get("ok",false) and app.state.flag("register"),"native registration")
 app.state.save_case();app.refresh_hud()
 ck(await walk_near(app,"story-punchclock"),"walk to actual June clock")
 app.interact_world("story-punchclock");await process_frame
 var clock=app.layer.get_node_or_null("PhysicalReceptionClock")
 ck(clock!=null and clock.ready_model,"real game opens optimized physical clock")
 if clock==null:quit(1);return
 var card=clock.point(1)+Vector2(8,3);var dest=clock.target()+Vector2(8,3)
 press(clock,card,true);move(clock,card+Vector2(4,0));press(clock,card+Vector2(4,0),false)
 ck(app.state.reception_clock_stage()=="unseen","short gesture does not commit native choice")
 press(clock,card,true);move(clock,dest);press(clock,dest,false);await process_frame
 ck(app.state.reception_clock_stage()=="seeking" and not app.modal,"actual gesture chooses compare and restores field control")
 var restored=load("res://scripts/State.gd").new()
 ck(restored.load_case() and restored.reception_clock_stage()=="seeking","native save preserves gesture receipt")
 ck(await walk_near(app,"story-quality-misdirected-mail"),"ordinary movement to second clue")
 app.interact_world("story-quality-misdirected-mail");await process_frame
 ck(app.state.reception_clock_stage()=="compared","native subsequent story clue follows correct route")
 ck(app.state.save_case("user://optimized-clock-case.json"),"native save after connected two-step story")
 ck(ProjectSettings.get_setting("application/config/version")=="0.198.0-alpha","exact 0.198 release metadata")
 app.queue_free();await process_frame;await process_frame
 print("FRESH NATIVE CLOCK ",count," checks ",fails," failures");quit(1 if fails else 0)
