extends SceneTree
const State=preload("res://scripts/State.gd")
var checks=0
var fail=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fail+=1;push_error(msg)
func _initialize():call_deferred("run")
func pause(t:float):await create_timer(t).timeout
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func pull(w,i:int):
 var p=w.point_for(i);var t=w.target_for(i);press(w,p,true);move(w,t);press(w,t,false)
func tap(w,i:int):
 var p=w.point_for(i);press(w,p,true);press(w,p,false)
func input_action(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func value(s,kind:String):
 return s.g.astralTopology[kind] if kind in ["archive","gallery","tribunal"] else s.g.darkTopology.light
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await pause(.3)
 app.reduced_scene_motion=true
 var s=app.state
 var rows=[["archive","return-archive-before.json","archive-correlator","substituted"],["gallery","return-gallery-before.json","gallery-alignment","convergent"],["tribunal","179-tribunal-before.json","tribunal-choice","both"],["lamp","179-underpass-lamp.json","underpass-lamp","lamp"],["switch","179-underpass-switch.json","underpass-switch","switch"]]
 for row in rows:
  var kind=row[0]
  ck(s.load_case("user://"+row[1]),"earned "+kind+" fixture")
  app.start_case();await pause(.2)
  var offer=s.interact(row[2]);ck(offer.kind==("astralPuzzle" if kind in ["archive","gallery","tribunal"] else "darkPuzzle"),"actual field admits "+kind)
  app.handle(offer);await pause(.3)
  var w=app.layer.get_node_or_null("PhysicalRoute")
  ck(w!=null and w.ready_model,"actual GLB loaded for "+kind)
  if w==null or not w.ready_model:quit(1);return
  ck(app.layer.get_node_or_null("AstralPuzzleChoice0")==null and app.layer.get_node_or_null("DarkPuzzleChoice0")==null,"no answer menu "+kind)
  ck(w.parts.size()==(3 if kind in ["archive","gallery","tribunal"] else 2),"independently articulated parts "+kind)
  var before=s.g.duplicate(true)
  var count=w.drafts.size()
  if kind=="switch":pull(w,count)
  else:tap(w,count)
  await pause(.3)
  ck(value(s,kind)==null and s.g==before,"incorrect physical test leaves native case unchanged "+kind)
  w=app.layer.get_node_or_null("PhysicalRoute")
  ck(w!=null and w.ready_model,"physical instrument remains available after rejection "+kind)
  if w==null:quit(1);return
  # An incomplete movement does not commit a draft or state.
  var point=w.point_for(0);var target=w.target_for(0)
  press(w,point,true);move(w,point.lerp(target,.3));press(w,point.lerp(target,.3),false)
  ck(w.drafts[0]==0 and s.g==before,"partial drag restores initial relation "+kind)
  # Press Escape while a local draft is underway.
  point=w.point_for(0);target=w.target_for(0);press(w,point,true);move(w,target);input_action(w,"ui_cancel")
  ck(w.drafts[0]==0 and s.g==before,"cancel does not mutate relation "+kind)
  # Test native directional control for one physical component.
  w.selected=0;input_action(w,"ui_accept")
  for i in range(4):input_action(w,"ui_right")
  input_action(w,"ui_accept")
  ck(w.drafts[0]==1 and value(s,kind)==null,"controller manipulates actual component, no receipt until verified "+kind)
  # Restore it physically, then demonstrate the mouse path for every component.
  w.selected=0;input_action(w,"ui_accept")
  for i in range(4):input_action(w,"ui_left")
  input_action(w,"ui_accept")
  ck(w.drafts[0]==0 and value(s,kind)==null,"controller can reverse local movement "+kind)
  for i in range(count):pull(w,i)
  ck(w.drafts.all(func(v):return float(v)>.9) and value(s,kind)==null,"all physical parts aligned but not yet committed "+kind)
  if kind=="switch":pull(w,count)
  else:tap(w,count)
  await pause(.55)
  ck(value(s,kind)==row[3],"native receipt committed by physical verification "+kind)
  if kind=="gallery":ck(State.AstralTopology.BRIDGE.all(func(v):return s.valid_cell(v,s.map_data())),"gallery bridge actually walkable")
  if kind in ["lamp","switch"]:ck(State.DarkTopology.BRIDGE.all(func(v):return s.valid_cell(v,s.map_data())),"underpass bridge actually walkable "+kind)
  ck(s.save_case("user://179-verified-"+kind+".json"),"persistent actual case "+kind)
  var restored=State.new();ck(restored.load_case("user://179-verified-"+kind+".json") and value(restored,kind)==row[3],"reloading preserves exact committed relation "+kind)
  app.close_panel();await pause(.15)
 print("LIVE ROUTE INSTRUMENTS ",checks-fail,"/",checks)
 quit(int(fail>0))
