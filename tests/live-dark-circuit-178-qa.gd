extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(sec:float):await create_timer(sec).timeout
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func pull(w,part:int):
 press(w,w.point_for(part),true);var p=w.drag_target(part);move(w,p);press(w,p,false)
func tap(w,part:int):
 var p=w.point_for(part);press(w,p,true);press(w,p,false)
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await pause(.3)
 var s=app.state
 for row in [["return-signal-before.json","circuit","signal-patchboard"],["return-platform-prepared.json","intervention","dark-speaker"]]:
  var kind=row[1]
  ck(s.load_case("user://"+row[0]),"earned "+kind+" fixture")
  app.start_case();await pause(.3)
  var r=s.interact(row[2]);ck(r.kind==("darkPuzzle" if kind=="circuit" else "darkResolution"),"native actual field interaction "+kind)
  app.show_dark_puzzle(kind);await pause(.3)
  var w=app.layer.get_node_or_null("LiveCircuitWorkbench")
  ck(w!=null and w.ready_model and w.phase==0,"live independent 3D circuit with two feeds "+kind)
  if w==null or not w.ready_model:quit(1);return
  ck(w.amber_powered and w.exit_powered and w.parts.size()==3,"separate active amber and white indicators")
  ck(app.layer.get_node_or_null("DarkPuzzleChoice0")==null,"no old answer menu")
  var before=s.g.duplicate(true)
  pull(w,1);await pause(.35);ck(s.g==before,"wrong physical EXIT lever does not alter native state")
  w=app.layer.get_node_or_null("LiveCircuitWorkbench");ck(w!=null and w.amber_powered and w.exit_powered,"wrong feed leaves both lamps as they were")
  press(w,w.point_for(0),true);move(w,w.point_for(0)+Vector2(0,1));press(w,w.point_for(0)+Vector2(0,1),false)
  ck(s.g==before,"incomplete physical lever draft spends nothing")
  pull(w,0);await pause(.35)
  ck(s.g.darkTopology[kind].size()==1 and not s.flag("darkFiled"),"physical horn isolation commits only first step")
  w=app.layer.get_node_or_null("LiveCircuitWorkbench")
  ck(w!=null and w.phase==1 and not w.amber_powered and w.exit_powered,"actual amber lamp dark, independent white EXIT lit")
  if w==null:quit(1);return
  ck(s.save_case("user://178-"+kind+"-mid.json"),"real partial circuit saved")
  var loaded=load("res://scripts/State.gd").new();ck(loaded.load_case("user://178-"+kind+"-mid.json") and loaded.g.darkTopology[kind].size()==1,"partial physical state survives reload")
  before=s.g.duplicate(true)
  pull(w,0);await pause(.35);ck(s.g==before,"wrong second observation cannot complete")
  w=app.layer.get_node_or_null("LiveCircuitWorkbench")
  tap(w,2);await pause(.35)
  ck(s.g.darkTopology[kind].size()==2,"physical independent white EXIT test verifies complete step")
  if kind=="intervention":ck(s.flag("darkFiled") and not s.flag("darkReunited"),"June may choose exit, not already rescued")
  app.close_panel();await pause(.15)
 print("LIVE DARK CIRCUIT ",checks-fails,"/",checks);quit(int(fails>0))
