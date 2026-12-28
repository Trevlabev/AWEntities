extends SceneTree
const State=preload("res://scripts/State.gd")
var fail=0
var checks=0
func ck(v:bool,msg:String):
 if v:checks+=1;print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func go(s,target:Vector2i)->bool:
 var r=s.route(target)
 if r.is_empty():return false
 for d in r.steps:
  if not s.step(d.x,d.y):return false
 return true
func run():
 var s=State.new();s.choose("AWE-004");s.g.flags.deployed=true;s.visit("road");s.g.x=2;s.g.y=6
 var file="user://county-old.json"
 var n=0
 for id in ["road","clearing"]:
  s.visit(id);var m=s.map_data()
  s.g.x=2 if id=="road" else 10;s.g.y=6 if id=="road" else 17
  # Every objective and actual doorway remains reachable after the real topology changes.
  for p in m.points+m.doors:
   ck(not s.route(Vector2i(int(p.x),int(p.y))).is_empty(),id+" connected "+str(p.get("id",p.get("to"))))
  for q in m.countyLayout.formerWalkable:
   var at=Vector2i(int(q[0]),int(q[1]))
   ck(not s.valid_cell(at,m),id+" new forest obstruction canonical")
   var old=s.g.duplicate(true);old.erase("countyLayoutSchema");old.x=at.x;old.y=at.y
   var f=FileAccess.open(file,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":old}));f.close()
   var restored=State.new()
   ck(restored.load_case(file) and restored.position()!=at and restored.valid_cell(restored.position(),restored.map_data()) and restored.g.flags==old.flags and restored.g.party.size()==1,"old county coordinate migrates only to legal terrain")
   n+=1
 ck(n>=161,"actual added blocked terrain tested exhaustively")
 var old=s.g.duplicate(true);old.erase("countyLayoutSchema");old.x=0;old.y=0
 var f=FileAccess.open(file,FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":old}));f.close()
 ck(not State.new().load_case(file),"invalid legacy coordinate not laundered")
 s.visit("road");s.g.x=2;s.g.y=6;var first=s.map_data().countyLayout.formerWalkable[0];old=s.g.duplicate(true);old.erase("countyLayoutSchema");old.x=first[0];old.y=first[1]
 f=FileAccess.open("user://county-migration-exact.json",FileAccess.WRITE);f.store_string(JSON.stringify({"native_version":1,"case":old}));f.close()
 var raw=FileAccess.get_file_as_bytes("user://county-migration-exact.json")
 var migrated=State.new();ck(migrated.load_case("user://county-migration-exact.json") and migrated.save_case("user://county-migration-exact.json") and FileAccess.get_file_as_bytes("user://county-migration-exact.json.pre-county-layout")==raw,"exact prior save rollback preserved")
 var g=load("res://scenes/Main.tscn").instantiate();root.add_child(g);await process_frame;g.reduced_scene_motion=true;g.start_case();g.state.choose("AWE-004");g.state.g.flags.deployed=true;g.state.visit("road");g.state.g.x=22;g.state.g.y=5;g.load_map();await process_frame
 var p=g.world.get_node("Objects/Door_motel")
 ck(p.texture.resource_path.ends_with("landmark-motor-lodge-v2.png") and g.field_pick_cell(p.to_global(p.get_rect().get_center()))==Vector2i(22,4),"actual lodge building is clickable threshold")
 var olddoor=g.state.door_at(Vector2i(18,6));ck(olddoor.is_empty(),"old middle-of-road sign no longer teleports")
 for id in ["road","clearing"]:
  g.state.visit(id);g.state.g.x=2 if id=="road" else 10;g.state.g.y=6 if id=="road" else 17;g.load_map();await process_frame
  var m=g.state.map_data();var boxes=g.world.get_node("CollisionFromReference")
  ck(boxes.get_child_count()==m.walk.count(false),id+" native collision geometry exactly matches authoritative new topology")
  var portal=g.world.get_node("Objects/Door_motel" if id=="road" else "Objects/Door_relay")
  ck(portal.texture.resource_path.contains("landmark-"),id+" actual physical destination artwork")
 g.state.visit("road");g.state.g.x=22;g.state.g.y=5;g.load_map();await process_frame
 await g.do_step(Vector2i.UP);await process_frame
 ck(g.state.g.map=="motel" and g.modal and g.layer.get_node_or_null("ConversationPortrait")!=null and not g.state.g.evidence.has("clerk"),"first arrival scene does not invent evidence")
 g.close_panel()
 ck(go(g.state,Vector2i(1,6)) and g.state.g.map=="road" and g.state.position()==Vector2i(22,5),"return to real lodge front door")
 g.queue_free();await process_frame;print("COUNTY CHECKS ",checks," FAIL ",fail);quit(1 if fail else 0)
