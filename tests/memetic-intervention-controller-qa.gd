extends SceneTree
const D=preload("res://scripts/MemeticDomain.gd")
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func key(control:Control,k:int):
 var ev=InputEventKey.new();ev.keycode=k;ev.physical_keycode=k;ev.pressed=true;control._gui_input(ev);await process_frame
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 for mode in ["approach","assembly","threshold","interior"]:
  ck(app.state.load_case("user://155-intervention-"+mode+".json"),"earned fixture "+mode)
  app.reduced_scene_motion=true;app.start_case();await process_frame
  var row=D.spec_for_map(app.state.g.map)
  app.interact_world(row.points[2]);await process_frame
  var t=app.layer.get_node_or_null("LiveMemeticIntervention")
  if t==null:ck(false,"actual console");quit(1);return
  t.grab_focus()
  var before=app.state.g.duplicate(true)
  if mode=="approach":
   await key(t,KEY_ENTER);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
   await key(t,KEY_ENTER);await key(t,KEY_LEFT);await key(t,KEY_ENTER)
  elif mode=="assembly":
   await key(t,KEY_ENTER)
   for i in range(5):await key(t,KEY_LEFT)
   await key(t,KEY_ENTER)
  else:
   await key(t,KEY_ENTER);await key(t,KEY_RIGHT);await key(t,KEY_ENTER)
  ck(t.can_confirm() and app.state.g==before,"accessible physical manipulation prepares relationship without commitment "+mode)
  ck(t.controls[t.focus]=="MA_Record" and not app.layer.has_node("MemeticInterventionConfirm"),"focus is actual record component "+mode)
  await key(t,KEY_ENTER);await key(t,KEY_ENTER);await process_frame;await process_frame
  ck(D.completed(app.state.g,row),"native confirmation "+mode)
  app.close_panel()
 print("MEMETIC INTERVENTION CONTROLLER ",checks-fails,"/",checks);quit(int(fails>0))
