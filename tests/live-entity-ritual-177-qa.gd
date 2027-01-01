extends SceneTree
var checks=0
var fails=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS ",msg)
 else:fails+=1;push_error(msg)
func _initialize():call_deferred("run")
func wait():await create_timer(.65).timeout
func key(w,a:String):
 var e=InputEventAction.new();e.action=a;e.pressed=true;w._gui_input(e)
func press(w,p:Vector2,down:bool):
 var e=InputEventMouseButton.new();e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;w._gui_input(e)
func move(w,p:Vector2):
 var e=InputEventMouseMotion.new();e.position=p;w._gui_input(e)
func drag(w,i:int,p:Vector2):
 press(w,w.point_for(i),true);move(w,p);press(w,p,false)
func operate(w,i:int):
 if i in [1,6]:
  press(w,w.point_for(i),true);press(w,w.point_for(i),false)
 elif i==4:
  drag(w,i,w.dial_target())
 else:
  press(w,w.point_for(i),true);var p=w.drag_target(i);move(w,p);press(w,p,false)
func near(s,map:String,id:String)->bool:
 s.visit(map)
 for p in s.field_points():
  if p.id==id:
   for step in [Vector2i(0,1),Vector2i(1,0),Vector2i(-1,0),Vector2i(0,-1)]:
    var q=Vector2i(p.x,p.y)+step
    if s.valid_cell(q,s.map_data()) and s.point_at(q).is_empty() and s.door_at(q).is_empty():
     s.g.x=q.x;s.g.y=q.y;return s.nearby(id)
 return false
func run():
 var main=load("res://scenes/Main.tscn").instantiate();root.add_child(main);await wait()
 var s=main.state
 var sites={"motel:wild61":[1,3,4,5],"office:wild62":[0,8,1,3,4,5],"astral_archive:wild101":[0,7,1,4,3,5],"astral_gallery:gallery-wild24":[0,9,1,3,4,5],"thirteen:wild125":[0,9,2,3,4,5]}
 for site in sites:
  ck(s.load_case("user://episode-zero-qualified-AWE-004.json"),"load campaign-earned save for "+site)
  var pair=site.split(":");ck(near(s,pair[0],pair[1]),"position beside actual available object "+site)
  if s.DirectExposure.optional_site(site):
   ck(s.read_field_phenomenon(pair[1]).get("ok",false),"native independent field observation "+site)
  ck(s.start_direct_exposure(site).get("ok",false),"native admission "+site)
  main.start_case();await wait()
  var w=main.layer.get_node_or_null("LiveEntityRitual")
  ck(w!=null and w.ready_model,"real imported 3D components "+site)
  if w==null or not w.ready_model:quit(1);return
  ck(w.parts.size()==10 and main.layer.find_child("RitualTool_*",true,false)==null and main.layer.get_node_or_null("RitualInputMode")==null and main.layer.get_node_or_null("WitnessReadingTable")==null,"no legacy command menu "+site)
  var before=s.g.duplicate(true);var pos=w.point_for(3)
  press(w,pos,true);move(w,pos+Vector2(1,0));press(w,pos+Vector2(1,0),false);await wait()
  ck(s.g==before,"incomplete real manipulation cancels no turn "+site)
  key(w,"ui_accept");key(w,"ui_cancel");ck(s.g==before,"keyboard draft cancels no turn "+site)
  var i=0
  for part in sites[site]:
   w=main.layer.get_node_or_null("LiveEntityRitual")
   if w==null or not w.ready_model:ck(false,"object disappeared before completion "+site);quit(1);return
   var old:int=s.direct_exposure_details().turn
   operate(w,part);await wait()
   i+=1
   if i<sites[site].size():
    ck(s.direct_exposure_active() and int(s.direct_exposure_details().get("turn",-99))==old+1,"physical operation commits exactly one native turn "+site+" "+str(part))
  ck(not s.direct_exposure_active() and s.g.directExposure.resolved.has(site),"proper bound partner receipt "+site)
  ck(s.save_case("user://177-"+pair[1]+"-bound.json"),"save native result "+site)
  main.close_panel()
 print("LIVE ENTITY RITUALS ",checks-fails,"/",checks);quit(int(fails>0))
