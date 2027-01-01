extends SceneTree
const S=preload("res://scripts/State.gd")
var pass_count=0
var fail_count=0
func ck(ok:bool,m:String):
 if ok:pass_count+=1;print("PASS ",m)
 else:fail_count+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("user://"+name+".png")
func run():
 var s=S.new()
 ck(s.load_case("user://ordinary-resolution-before.json"),"earned resolved case at reception")
 if fail_count>0:quit(1);return
 var employees=s.field_points().filter(func(p):return p.id=="ordinary-employee")
 ck(employees.size()==1 and employees[0].label=="MAREN ELLIS","employee physically follows the filed case into reception")
 ck(not s.field_points().any(func(p):return p.id=="ordinary-transfer"),"classified transfer no longer a floor collectible")
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 app.state=s;app.reduced_scene_motion=true;app.start_case();await process_frame
 var n=app.world.get_node_or_null("Objects/Point_ordinary-employee")
 ck(n!=null and n.material!=null and app.speaker_portrait("maren")!=null,"consistent distinct employee sprite and portrait")
 if n!=null:
  var destination=n.position
  app.reduced_scene_motion=false
  app.play_ordinary_employee_arrival()
  await create_timer(.35).timeout
  ck(n.position!=destination and n.get_meta("maren_action","")=="walk","real authored walk underway")
  await capture("ordinary-maren-walking")
  while app.busy:await process_frame
  ck(n.position==destination and n.get_meta("maren_action","")=="idle","walk settles at the physical reception anchor")
  await capture("ordinary-maren-arrival")
 var q=s.ordinary_hours_action("ordinary-personnel","close","user://162-ordinary-aftermath.json")
 ck(q.get("ok",false) and q.pages.any(func(p):return p.get("role","")=="maren"),"named employee participates in real case disposition")
 app.refresh_field_objects();await process_frame
 if q.get("ok",false):
  app.show_pages(q.pages,app.close_panel);await process_frame
  await create_timer(.8).timeout
  await capture("ordinary-maren-portrait")
 ck(not app.world.get_node("Objects").has_node("Point_ordinary-employee"),"paid leave removes resolved employee from mandatory space")
 var restored=S.new();ck(restored.load_case("user://162-ordinary-aftermath.json") and restored.g.ordinaryHours.reassigned,"assignment outcome persists across restart")
 print("ORDINARY AFTERMATH ",pass_count,"/",pass_count+fail_count);quit(int(fail_count>0))
