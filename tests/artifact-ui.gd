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
func point_at(s:RefCounted,map:String,id:String)->bool:
 if not s.g.visited.has(map):return false
 if s.g.map!=map:s.visit(map)
 for t in s.field_points():
  if t.id!=id:continue
  var target=Vector2i(t.x,t.y)
  for d in [Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
   if s.valid_cell(target+d,s.map_data()):
    s.g.x=target.x+d.x;s.g.y=target.y+d.y;return s.nearby(id)
 return false
func slider(n:Control,i:int,v:int):
 var orig:Vector2=n.point_for(i)
 var span=.34 if n.kind=="phone" else .0625 if i<2 else .175
 var pos:Vector2=n.point_world(n.parts[i].global_position+Vector3((v-n._num(i))*span,.045,0))
 var off=Vector2(2,1) if n._nearest(orig+Vector2(2,1))==i else Vector2.ZERO
 await drag(n,orig+off,pos+off)
 ck(n._num(i)==v,n.kind+" pointer slider "+str(i)+" matches "+str(v))
func finish_record(s:RefCounted,id:String):
 ck(s.g.rituals.get(id,{}).get("bound",false),id+" native binding receipt")
 var file="user://quality-"+id+".json"
 ck(s.save_case(file),id+" save")
 var reloaded=load("res://scripts/State.gd").new()
 ck(reloaded.load_case(file) and reloaded.g.rituals.get(id,{}).get("bound",false),id+" saved receipt reloads")
func run():
 ck(OS.get_environment("AWE_RITUAL_OVERLAY").is_empty() or ProjectSettings.load_resource_pack(OS.get_environment("AWE_RITUAL_OVERLAY"),true),"exact candidate overlay")
 var S=load("res://scripts/State.gd");var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.reduced_scene_motion=true
 for id in ["phone","clock","key"]:
  var s=S.new();ck(s.load_case("user://return-before-rupture.json"),id+" earned visited-map case")
  m.state=s;m.start_case();await process_frame;m.cancel_cast_intro()
  var d=s.artifact_details(id)
  ck(point_at(s,str(d.map),str(d.point)),id+" focused position at visited real map")
  var observed=s.interact(str(d.point));print("observed ",id," ",observed.get("kind","")," ",s.artifact_details(id).can_ritual)
  ck(s.artifact_details(id).can_ritual,id+" native admission after observation")
  if not s.artifact_details(id).can_ritual:continue
  m.load_map();m.show_artifact_ritual(id);await process_frame;await process_frame
  var n=m.layer.get_node_or_null("LiveArtifactObject")
  ck(n!=null and n.ready_model,id+" real modeled evidence surface")
  if n==null or not n.ready_model:continue
  if id=="key":
   var before=s.g.duplicate(true)
   var p:Vector2=n.point_for(0);var z:Vector2=n.point_world(n.key_dish.global_position+Vector3(0,.065,0))
   await drag(n,p,p);ck(s.g==before,"key short drag has no durable effect")
   await drag(n,p+Vector2(2,1),z);ck(int(s.g.rituals.get(id,{}).get("step",0))==1,"key placed in dish")
   m.close_panel();await process_frame
   ck(point_at(s,"hall","key-staff-hatch"),"staff latch real visited map and point")
   s.interact("key-staff-hatch");ck(int(s.g.rituals.get(id,{}).get("step",0))==2,"actual latch witness")
   ck(point_at(s,"motel","story-keyrack"),"key rack revisited")
   m.load_map();m.show_artifact_ritual(id);await process_frame;await process_frame
   n=m.layer.get_node_or_null("LiveArtifactObject");ck(n!=null and n.phase==2,"key evidence attestation")
   if n==null:continue
   for i in range(2):
    p=n.point_for(i);z=n.point_world(n.boundaries[1].global_position+Vector3(0,.045,.04 if i==0 else -.04))
    await drag(n,p,z);ck(n.draft[i]=="staff","key token "+str(i)+" reaches observed staff boundary")
   await drag(n,n.point_for(2),n.point_for(2));await process_frame
  else:
   var before=s.g.duplicate(true)
   var wanted:Array=[1,3,2] if id=="phone" else [5,0,3]
   for i in range(3):await slider(n,i,wanted[i])
   ck(s.g==before,id+" physical draft has not committed until TEST")
   await drag(n,n.point_for(3),n.point_for(3));await process_frame
  finish_record(s,id);m.close_panel();await process_frame
 print("ARTIFACT UI RESULT ",count," FAILURES ",fail)
 quit(1 if fail else 0)
