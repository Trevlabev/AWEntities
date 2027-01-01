extends SceneTree
const S=preload("res://scripts/State.gd")
const D=preload("res://scripts/MemeticDomain.gd")
var checks=0
var fails=0
func ck(ok:bool,m:String):
 checks+=1
 if ok:print("PASS ",m)
 else:fails+=1;printerr("FAIL ",m)
func _initialize():call_deferred("run")
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func operate(t:Control,mode:String,want:bool):
 if mode=="assembly":
  var a=t.part_point("MA_Fader");var b=t.fader_point(0) if want else a.lerp(t.fader_point(0),.11)
  await drag(t,a,b)
 elif mode=="approach":
  await drag(t,t.part_point("MA_Overlay"),t.overlay_point())
  ck(t.aligned and not t.can_confirm(),"copied plate physically registered before route choice")
  await drag(t,t.part_point("MA_Pin"),t.drop_point(0 if want else 1))
 else:
  var name="MA_Probe" if mode=="threshold" else "MA_Pin"
  await drag(t,t.part_point(name),t.drop_point(1 if want else 0))
func run():
 var app=load("res://scenes/Main.tscn").instantiate();root.add_child(app);await process_frame
 for mode in ["approach","assembly","threshold","interior"]:
  ck(app.state.load_case("user://155-intervention-"+mode+".json"),"earned fixture "+mode)
  app.reduced_scene_motion=true;app.start_case();await process_frame
  var row=D.spec_for_map(app.state.g.map)
  if row.get("id")!=mode:quit(1);return
  app.interact_world(row.points[2]);await process_frame
  var t=app.layer.get_node_or_null("LiveMemeticIntervention")
  ck(t!=null and t.mode==mode,"actual physical console "+mode)
  if t==null:quit(1);return
  var before=app.state.g.duplicate(true)
  var default_gain=0.0
  if mode=="assembly":
   ck(t.chorus_player!=null and t.witness_player!=null,"existing vocal sample channels use independent audio players")
   default_gain=t.chorus_player.volume_db

  ck(not app.layer.has_node("MemeticInterventionConfirm") and not t.can_confirm(),"no generic menu or unprepared intervention")
  await drag(t,t.part_point("MA_Record"),t.part_point("MA_Record"))
  ck(app.state.g==before and not t.can_confirm(),"premature physical record contact rejected")
  await operate(t,mode,false)
  ck(t.can_confirm(),"wrong relation can be deliberately tested")
  await drag(t,t.part_point("MA_Record"),t.part_point("MA_Record"));await process_frame;await process_frame
  ck(app.state.g==before,"wrong action never mutates native case "+mode)
  t=app.layer.get_node_or_null("LiveMemeticIntervention")
  ck(t!=null and not t.can_confirm(),"local instrument permits a new attempt")
  if t==null:quit(1);return
  await operate(t,mode,true)
  if mode=="assembly":
   ck(t.chorus_player.volume_db<default_gain-12.0 and is_equal_approx(t.witness_player.volume_db,t.base_gain-13.0),"actual fader attenuates the chorus, not independent witness")
  ck(t.can_confirm() and app.state.g==before,"draft physical manipulation does not commit")
  await drag(t,t.part_point("MA_Record"),t.part_point("MA_Record"));await process_frame;await process_frame
  ck(D.completed(app.state.g,row),"actual attestation settles "+mode)
  var domain=app.world.get_node("Objects/MemeticDomainField")
  ck(domain.settled,"visual native environmental transformation "+mode)
  if mode=="interior":ck(domain.bridge.visible and not domain.closed_span.visible and app.state.valid_cell(Vector2i(17,12),app.state.map_data()),"actual traversable bridge appears")
  app.close_panel()
 print("MEMETIC INTERVENTIONS ",checks-fails,"/",checks);quit(int(fails>0))
