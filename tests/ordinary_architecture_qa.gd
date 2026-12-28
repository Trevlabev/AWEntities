extends SceneTree
var fails=0
func ck(v:bool,m:String):
 if v:print("PASS "+m)
 else:fails+=1;push_error("FAIL "+m)
func _initialize():call_deferred("run")
func run():
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame
 g.start_case();g.state.choose("AWE-004");g.state.g.flags.deployed=true
 var mats={}
 for id in ["reception","orientation","lab","operations","motel","hall","office","service","relay","reservoir","archive","annex"]:
  g.state.visit(id);g.state.g.x=2;g.state.g.y=6
  var before=g.state.g.duplicate(true);g.load_map();await process_frame
  var floor=g.world.get_node("ContinuousFloor")
  ck(floor.texture.resource_path.ends_with("interior-"+id+".webp"),id+" scale-authored material plate")
  mats[floor.texture.resource_path]=true
  ck(floor.texture.get_size()==Vector2(960,576),id+" true 2x room resolution")
  for d in g.state.map_data().doors:
   var portal=g.world.get_node("Objects/Door_"+str(d.to))
   var meta=portal.get_meta("physical_threshold")
   if meta.direction in ["west","east"] and int(d.x) in [1,18]:
    ck(portal.texture.resource_path.contains("cutaway-"),id+" "+d.to+" attached wall cutaway")
    var rect=portal.get_rect()
    var a=portal.to_global(rect.position);var b=portal.to_global(rect.end)
    ck(a.x<=1.0 if meta.direction=="west" else b.x>=479.0,id+" "+d.to+" physical frame touches perimeter")
    ck(g.field_pick_cell(portal.to_global(rect.get_center()))==Vector2i(d.x,d.y),id+" "+d.to+" direct click targets authoritative transition")
   if meta.direction=="north" and int(d.y)==2:
    ck(portal.texture.resource_path.contains("recessed-"),id+" "+d.to+" north door fitted to rear wall")
   if meta.direction=="south" and int(d.y)==10:
    ck(portal.texture.resource_path.contains("recessed-"),id+" "+d.to+" south sill connected to cutaway perimeter")
    ck(portal.to_global(portal.get_rect().end).y>=287.0,id+" "+d.to+" south sill reaches outer edge")
  ck(g.state.g==before,id+" visual changes do not affect canonical state")
 ck(mats.size()==12,"distinct material composition for each ordinary room")
 g.state.visit("guest04");g.state.g.x=10;g.state.g.y=9;g.load_map();await process_frame
 ck(g.action_button.visible and g.action_button.text=="E · ENTER / GUEST CORRIDOR","exit text fits contextual control")
 ck(g.action_button.tooltip_text=="Twelve Pines / Guest Corridor","full place retained in tooltip")
 g.state.visit("operations");g.state.g.x=17;g.state.g.y=6;g.state.g.flags.deployed=false;g.load_map();await process_frame
 var door=g.world.get_node("Objects/Door_road");var closed=door.texture.resource_path
 g.state.g.flags.deployed=true;g.refresh_hud()
 ck(closed.contains("secured") and door.texture.resource_path.contains("open"),"gate texture reflects committed authorization")
 for a in g.find_children("*","AudioStreamPlayer",true,false):a.stop()
 g.queue_free();await process_frame;quit(1 if fails else 0)
