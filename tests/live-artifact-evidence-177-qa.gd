extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func wait():await create_timer(.65).timeout
func near(s,map:String,id:String)->bool:
 # Isolated presentation test positions genuine earned save at available sites.
 s.g.map=map
 for p in s.field_points():
  if p.id==id:
   s.g.x=p.x;s.g.y=p.y;return s.nearby(id)
 return false
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func operate(w,i:int,n:int):
 w.selected=i;key(w,"ui_accept")
 for j in range(absi(n)):key(w,"ui_up" if n>0 else "ui_down")
 key(w,"ui_accept")
func drag(w,a:Vector2,b:Vector2):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=true;e.position=a;w._gui_input(e)
 var m=InputEventMouseMotion.new();m.position=b;w._gui_input(m)
 e.pressed=false;e.position=b;w._gui_input(e)
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await wait()
 var s=main.state
 for id in ["phone","clock"]:
  ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"earned fixture "+id)
  ck(near(s,"orientation" if id=="phone" else "reception","call" if id=="phone" else "story-punchclock"),"actual observed object available "+id)
  ck(s.artifact_details(id).can_ritual,"native gate admits "+id)
  main.start_case();await wait();main.show_artifact_ritual(id);await wait()
  var w=main.layer.get_node_or_null("LiveArtifactObject")
  ck(w!=null and w.ready_model,"actual 3D object and moving parts "+id)
  if w==null or not w.ready_model:quit(1);return
  ck(main.layer.get_node_or_null("RelationInstrument")==null,"old abstract control panel absent")
  var before=s.g.duplicate(true)
  operate(w,3,0);await wait()
  ck(s.g==before,"incorrect physical readings don't mutate native case")
  w=main.layer.get_node_or_null("LiveArtifactObject")
  if w==null:quit(1);return
  if id=="phone":
   operate(w,1,2);operate(w,2,1)
   ck(w.draft==[1,3,2],"physical pause runner settings")
  else:
   operate(w,0,5);operate(w,2,2)
   ck(w.draft==[5,0,3],"physical punched card offset and interval")
  ck(s.g==before,"moving physical parts does not mutate case")
  operate(w,3,0);await wait()
  ck(s.artifact_details(id).record.bound,"actual recorder/punch lever commits native binding")
  main.close_panel()
 ck(s.load_case("user://return-before-rupture.json"),"earned motel fixture")
 ck(near(s,"motel","story-keyrack"),"actual key rack reached")
 s.interact("story-keyrack")
 ck(s.artifact_details("key").can_ritual,"actual native rack observation permits placement")
 main.start_case();await wait();main.show_key_ritual();await wait()
 var w=main.layer.get_node_or_null("LiveArtifactObject")
 ck(w!=null and w.ready_model,"actual 3D key, rack and dish")
 if w==null or not w.ready_model:quit(1);return
 drag(w,w.point_for(0),w.point_world(w.key_dish.global_position+Vector3(0,.07,0)));await wait()
 ck(s.artifact_details("key").record.step==1,"real key placed, requires independent field inspection")
 main.close_panel()
 ck(near(s,"hall","key-staff-hatch"),"staff latch reached")
 s.interact("key-staff-hatch")
 ck(s.artifact_details("key").record.step==2,"native latch attests independent observation")
 ck(near(s,"motel","story-keyrack"),"returned to key rack")
 main.start_case();await wait();main.show_key_ritual();await wait()
 w=main.layer.get_node_or_null("LiveArtifactObject")
 ck(w!=null and w.ready_model and w.parts.size()==3,"two physical boundary witnesses and key")
 if w!=null:ck(w.parts[2].global_position.distance_to(w.key_dish.global_position)<.12,"key remains physically in Mara’s dish after the independent latch reading")
 if w==null:quit(1);return
 operate(w,0,1);operate(w,1,-1);ck(w.draft==["staff","staff"],"two independent tokens placed at staff boundary")
 operate(w,2,0);await wait()
 ck(s.artifact_details("key").record.bound,"touch key attests native return relation")
 print("LIVE ARTIFACTS ",checks-fails,"/",checks);quit(int(fails>0))
