extends SceneTree
const S=preload("res://scripts/State.gd")
var checks=0
var fails=0
func ck(ok:bool,why:String):
 checks+=1
 if ok:print("PASS ",why)
 else:fails+=1;printerr("FAIL ",why)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var route=s.route(target)
 if route.is_empty():return false
 for d in route.steps:
  if not s.step(d.x,d.y):return false
 return true
func drag(n:Control,a:Vector2,b:Vector2):
 var tx=n.get_global_transform_with_canvas()
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=tx*a;root.push_input(e,true);await process_frame
 var move=InputEventMouseMotion.new();move.button_mask=MOUSE_BUTTON_MASK_LEFT;move.position=tx*b;root.push_input(move,true);await process_frame
 e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=false;e.position=tx*b;root.push_input(e,true);await process_frame
func capture(name:String):
 if DisplayServer.get_name()=="headless":return
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(OS.get_environment("EVIDENCE")+"/"+name+".png")
func run():
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 for item in [["return-before-rupture.json","office","wild62",1,0],["return-gallery-bridge.json","astral_gallery","gallery-wild24",2,0],["return-archive-before.json","astral_archive","wild101",0,1],["return-carrier-field.json","thirteen","wild125",2,0]]:
  var s=S.new();ck(s.load_case("user://"+item[0]),"earned case "+item[1]);s.set_ecology_enabled(false)
  if s.g.map!=item[1]:
   for d in s.map_data().doors:
    if d.to==item[1]:ck(go(s,Vector2i(d.x,d.y)) and s.g.map==item[1],"native door "+item[1]);break
  var pts=s.field_points().filter(func(p):return p.id==item[2])
  if pts.is_empty():ck(false,"actual individual available "+item[1]);continue
  ck(go(s,Vector2i(pts[0].x,pts[0].y)) and s.nearby(item[2]),"reach entity "+item[1])
  m.state=s;m.start_case();m.reduced_scene_motion=true;await process_frame
  if s.g.map=="astral_archive":
   m.load_map();m.handle(s.interact(item[2]));await process_frame
  else:
   m.show_field_reading(item[2]);await process_frame
   var observe=m.layer.find_child("FieldObserve",true,false)
   if observe!=null:observe.pressed.emit();await process_frame
   var enter=m.layer.find_child("FieldDirectRitual",true,false)
   if enter!=null and not enter.disabled:enter.pressed.emit();await process_frame
  var begin=m.layer.find_children("*","Button",true,false).filter(func(n):return n.text=="BEGIN RITUAL")
  ck(begin.size()==1,"actual ritual admitted "+item[1])
  if begin.size()!=1:continue
  begin[0].pressed.emit();await process_frame
  # Use original exact native progression commands; comparison UI is operated via real input events.
  m.commit_direct_exposure("observe");await process_frame
  var before=s.g.duplicate(true)
  m.commit_direct_exposure("inscribe");await process_frame
  var t=m.layer.get_node_or_null("WitnessReadingTable")
  ck(t!=null,"default physical reading table "+item[1])
  ck(s.g==before,"opening reading table consumes no turn "+item[1])
  if t==null:continue
  var submit=m.layer.get_node("AttestWitnessReading")
  ck(submit.disabled,"nothing selected cannot submit")
  ck(root.gui_get_focus_owner()==t,"comparison receives immediate controller focus")
  ck(t.readings.size()==3 and t.images.size()==3 and t.images.all(func(a):return a is Texture2D),"three illustrated evidence readings")
  await capture(item[1]+"-reading")
  var cancel=InputEventJoypadButton.new();cancel.button_index=JOY_BUTTON_B;cancel.pressed=true;t._gui_input(cancel);await process_frame
  ck(s.g==before and not m.layer.has_node("WitnessReadingTable"),"controller back does not consume exposure")
  m.commit_direct_exposure("inscribe");await process_frame
  t=m.layer.get_node("WitnessReadingTable");submit=m.layer.get_node("AttestWitnessReading")
  await drag(t,t.token(item[4]).get_center(),t.slot().get_center())
  ck(t.ready() and not submit.disabled and s.g==before,"drag wrong record is reversible before commit")
  submit.pressed.emit();await process_frame
  ck(s.direct_exposure_details().step==0 and s.direct_exposure_details().turn==int(before.directExposure.active.actions.size()),"wrong conclusion spends exactly one turn and establishes nothing")
  m.commit_direct_exposure("inscribe");await process_frame
  t=m.layer.get_node("WitnessReadingTable")
  before=s.g.duplicate(true)
  for i in range(item[3]):
   var ev=InputEventJoypadButton.new();ev.button_index=JOY_BUTTON_DPAD_RIGHT;ev.pressed=true;t._gui_input(ev);await process_frame
  var confirm=InputEventJoypadButton.new();confirm.button_index=JOY_BUTTON_A;confirm.pressed=true;t._gui_input(confirm);await process_frame
  ck(t.ready() and t.staged==item[3] and s.g==before,"controller correctly stages record without exposure")
  ck(root.gui_get_focus_owner()==m.layer.get_node("AttestWitnessReading"),"controller focus moves to deliberate confirmation")
  await capture(item[1]+"-staged")
  m.layer.get_node("AttestWitnessReading").pressed.emit();await process_frame
  ck(s.direct_exposure_details().step==1,"correct physical attestation establishes original fact "+item[1])
 m.queue_free();await process_frame
 print("WITNESS PHYSICAL READINGS ",checks-fails,"/",checks);quit(int(fails>0))
