extends SceneTree
var count=0
var fail=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS ",msg)
 else:fail+=1;printerr("FAIL ",msg)
func _initialize():call_deferred("run")
func click(n:Control,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=n.get_global_transform_with_canvas()*p;root.push_input(e,true);await process_frame
func move(n:Control,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=n.get_global_transform_with_canvas()*p;e.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(e,true);await process_frame
func drag(n:Control,p:Vector2,z:Vector2):
 await click(n,p,true);await move(n,z);await click(n,z,false);await process_frame;await process_frame
func run():
 ck(OS.get_environment("AWE_RITUAL_OVERLAY").is_empty() or ProjectSettings.load_resource_pack(OS.get_environment("AWE_RITUAL_OVERLAY"),true),"exact 190 overlay plus binding candidate")
 var S=load("res://scripts/State.gd")
 var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame
 m.reduced_scene_motion=true
 for row in [["return-before-rupture.json","motel:wild61"],["return-archive-before.json","astral_archive:wild101"],["return-switch-offer.json","lab:return-switch"]]:
  var s=S.new();ck(s.load_case("user://"+row[0]),"earned "+row[0]);m.state=s;m.start_case();await process_frame;m.cancel_cast_intro()
  var site:String=row[1];var id:String=site.split(":")[1];var artifact=site.begins_with("lab:")
  for t in s.field_points():
   if t.id!=id:continue
   for d in s.route(Vector2i(t.x,t.y)).get("steps",[]):s.step(d.x,d.y)
  m.load_map();m.begin_direct_exposure(site);await process_frame;await process_frame
  ck(s.direct_exposure_active(),site+" actual in-world admission")
  var max_turns=10
  var surface_id=0
  while s.direct_exposure_active() and max_turns>0:
   max_turns-=1
   var n=m.layer.get_node_or_null("LiveReturnSwitch" if artifact else "LiveEntityRitual")
   if n==null or not n.ready_model:ck(false,site+" ready");break
   ck(m.layer.get_node_or_null("RitualInstruction")!=null,site+" actual UI has persistent guidance")
   if surface_id==0:surface_id=n.get_instance_id()
   else:ck(n.get_instance_id()==surface_id,site+" same actual rig retained across committed input")
   var next:Array=n.next_parts if artifact else n.suggested
   var i:int=next[0];var before=s.g.duplicate(true)
   if artifact and i==2:
    for j in [2,3]:
     await drag(n,n.point_for(j)+Vector2(3,1),n.dial_target_point(j))
   else:
    var p=n.point_for(i);var z=n.drag_target(i);var off=Vector2(3,1)
    if n._nearest(p+off)!=i:off=Vector2.ZERO
    var tap=(i in [5,6,8] if artifact else i in [1,6])
    if not tap:
     await drag(n,p+off,p+off);ck(s.g==before,site+" released short gesture without state mutation")
    if artifact and i!=0 or not artifact and i<7 and i!=4:z+=off
    await drag(n,p+off,p+off if tap else z)
   ck(s.g!=before,site+" native action was actually saved")
   if s.g==before:break
  var bound=s.g.returnSpine.artifact=="bound" if artifact else s.g.directExposure.resolved.has(site)
  ck(bound,site+" actual player receipt")
  if bound:
   var file="user://binding-quality-"+id+".json"
   ck(s.save_case(file),site+" save")
   var reloaded=S.new()
   ck(reloaded.load_case(file) and (reloaded.g.returnSpine.artifact=="bound" if artifact else reloaded.g.directExposure.resolved.has(site)),site+" saved binding persists")
  m.close_panel();await process_frame
 print("EARNED BINDING RESULT ",count," FAILURES ",fail)
 quit(1 if fail else 0)
