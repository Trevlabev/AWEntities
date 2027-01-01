extends SceneTree
var fails=0
var checks=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(sec:float):await create_timer(sec).timeout
func go(s,id:String)->bool:
 for p in s.field_points():
  if p.id!=id:continue
  var r=s.route(Vector2i(p.x,p.y))
  if r.is_empty():return false
  for d in r.steps:
   if not s.step(d.x,d.y):return false
  return s.nearby(id)
 return false
func door(s,to:String)->bool:
 if s.g.map==to:return true
 for d in s.map_data().doors:
  if d.to!=to:continue
  var r=s.route(Vector2i(d.x,d.y))
  if r.is_empty():return false
  for step in r.steps:
   if not s.step(step.x,step.y):return false
  return s.g.map==to
 return false
func action(s,id:String,value:String)->bool:
 if not go(s,id):ck(false,"near "+id);return false
 var r=s.ordinary_hours_action(id,value,"user://ordinary-174-qa.json")
 ck(r.get("ok",false),"native "+id+" / "+value)
 return r.get("ok",false)
func snap(name:String):
 if OS.get_environment("QA_OUT").is_empty():return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("QA_OUT")+"/"+name+".png")
func mouse(tool:Control,p:Vector2,pressed:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=pressed
 tool._gui_input(e)
func key(tool:Control,name:String):
 var e=InputEventAction.new();e.action=name;e.pressed=true;tool._gui_input(e)
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await pause(.25)
 var s=main.state
 if not s.load_case("user://episode-zero-qualified-AWE-004.json"):ck(false,"earned Episode Zero fixture");quit(1);return
 s.set_ecology_enabled(false)
 if s.g.map!="operations":
  if not door(s,"operations"):ck(false,"reachable Operations");quit(1);return
 var ev=s.interference_postcredits("user://ordinary-174-qa.json")
 if ev.get("id","")=="INT-10":ck(s.interference_acknowledge("INT-10","user://ordinary-174-qa.json"),"actual crisis acknowledged")
 if not action(s,"ordinary-start","start"):quit(1);return
 if not action(s,"ordinary-plan","inspect") or not action(s,"ordinary-plan","geometry"):quit(1);return
 if not door(s,"lab") or not door(s,"orientation"):ck(false,"reach Personnel");quit(1);return
 if not action(s,"ordinary-access","inspect") or not action(s,"ordinary-access","acceptance"):quit(1);return
 if not door(s,"reception") or not action(s,"ordinary-transfer","inspect") or not action(s,"ordinary-transfer","authorization"):quit(1);return
 if not door(s,"orientation") or not door(s,"lab") or not action(s,"ordinary-lab","control") or not door(s,"orientation"):quit(1);return
 ck(go(s,"ordinary-panel"),"actual designation reader reachable before consent")
 ck(s.save_case("user://181-ordinary-locked.json"),"earned locked reader case")
 if not action(s,"ordinary-employee","consent") or not action(s,"ordinary-marker","marker"):quit(1);return
 ck(go(s,"ordinary-panel"),"actual verified designation reader")
 ck(s.save_case("user://181-ordinary-ready.json"),"earned verified reader case")
 print("ORDINARY READER FIXTURES ",checks-fails,"/",checks);quit(int(fails>0))
