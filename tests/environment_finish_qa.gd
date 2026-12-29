extends SceneTree
const State=preload("res://scripts/State.gd")
const Finish=preload("res://scripts/EnvironmentFinish.gd")
const Composition=preload("res://scripts/WorldComposition.gd")
var checks=0
var failures=0
func ck(ok:bool,msg:String):
 checks+=1
 if ok:print("PASS "+msg)
 else:failures+=1;push_error(msg)
func _initialize():call_deferred("run")
func run():
 var reference=JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json"))
 var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/world-art-direction.json"))
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/environment-finish-manifest.json"))
 ck(manifest.maps.size()>=30,"complete material map inventory")
 for row in manifest.maps:
  var id=str(row.map)
  var map=reference.maps[id]
  var before=map.duplicate(true)
  var scene=load("res://scenes/Map_"+id+".tscn").instantiate();root.add_child(scene)
  var composition=Composition.new();composition.configure(scene,map,id,profiles[id]);scene.add_child(composition)
  var collision=scene.get_node("CollisionFromReference")
  var native_shapes=collision.get_children().map(func(n):return [n.position,n.shape.size])
  Finish.configure(scene,map,id)
  if id=="thirteen":Finish.apply_plate(scene,map,id,row.variant=="thirteen-settled")
  ck(collision.get_children().map(func(n):return [n.position,n.shape.size])==native_shapes,"original partition and collision shapes unchanged "+id)
  var plate=scene.get_node_or_null("ContinuousFloor") as Sprite2D
  ck(plate!=null and plate.texture.resource_path.ends_with(str(row.asset).get_file()),"actual bound material "+row.variant)
  ck(map==before,"visual-only map+collision "+row.variant)
  ck(plate!=null and absf(plate.texture.get_width()*plate.scale.x-map.width*24)<.001 and absf(plate.texture.get_height()*plate.scale.y-map.height*24)<.001,"exact map extent "+row.variant)
  if id in Finish.MOTEL+Finish.BUREAU and id!="expedition":
   var arch=scene.get_node_or_null("FloorDetails/FinishedArchitecture")
   ck(arch!=null and arch.get_child_count()>0,"actual layered dimensional wall "+id)
  if id in ["dark_street","dark_station","dark_platform"]:
   ck(scene.get_node_or_null("FloorDetails/FinishedRailwayArchitecture")!=null,"real railway architecture "+id)
  if id=="dark_street":
   ck(scene.get_node_or_null("FloorDetails/FinishedRailwayArchitecture/StreetLantern_4")!=null,"original detailed street lantern actually placed")
   ck(scene.get_node("Objects/Door_dark_station").texture.resource_path.ends_with("finish-dark-station-entry.png"),"canonical station portal uses new masonry facade")
  if id in Finish.MOTEL+Finish.BUREAU:
   ck(composition.finish_border!=null,"retained material supports cutaway rendering "+id)
  scene.queue_free();await process_frame
 var s=State.new();var m=load("res://scenes/Main.tscn").instantiate();root.add_child(m);await process_frame;m.state=s;m.start_case();await process_frame
 ck(m.world.get_node("ContinuousFloor").texture.resource_path.ends_with("finish-reception.webp"),"new investigation starts with real finished Directorate")
 ck(m.world.get_node("Objects/Obstacle_0").texture.resource_path.ends_with("finish-bureau-desk.png"),"reception desk uses dimensional original furniture")
 var before=s.g.duplicate(true);Finish.configure(m.world,s.map_data(),s.g.map)
 ck(s.g==before,"presentation pass cannot mutate durable state")
 print("ENVIRONMENT FINISH ",checks," checks, ",failures," failures");quit(1 if failures else 0)
