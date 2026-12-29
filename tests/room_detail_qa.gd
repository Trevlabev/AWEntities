extends SceneTree
const Finish=preload("res://scripts/EnvironmentFinish.gd")
const Composition=preload("res://scripts/WorldComposition.gd")
var count=0
var fail=0
func ck(ok:bool,msg:String):
 count+=1
 if ok:print("PASS "+msg)
 else:fail+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
func run():
 var d=JSON.parse_string(FileAccess.get_file_as_string("res://data/reference.json"))
 var profiles=JSON.parse_string(FileAccess.get_file_as_string("res://data/world-art-direction.json"))
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/room-detail-manifest.json"))
 ck(manifest.size()==18,"eighteen authored assets and paired threshold states")
 for row in manifest:
  ck(ResourceLoader.exists("res://assets/world/dressing/"+str(row.asset)),"imported runtime "+str(row.asset))
 var seen={}
 for id in ["motel","hall","office","guest04","guest08","guest12","thirteen","reception","lab","operations","archive","annex"]:
  var m=d.maps[id];var old=m.duplicate(true)
  var scene=load("res://scenes/Map_"+id+".tscn").instantiate();root.add_child(scene)
  var comp=Composition.new();comp.configure(scene,m,id,profiles[id]);scene.add_child(comp)
  var obj=scene.get_node("Objects")
  var partitions=obj.get_node_or_null("AuthoredPartitions")
  if partitions:
   for n in partitions.get_children():
    ck(n.texture.resource_path.contains("detail-"),"actual finished partition "+id+" "+str(n.name))
  for n in obj.get_children():
   if n is Sprite2D and n.has_meta("detail_prop"):
    var name=str(n.get_meta("detail_prop"));seen[name]=true
    ck(n.texture.resource_path.ends_with("detail-"+name+".png"),"physical sprite actually uses authored art "+id+" "+str(n.name))
    ck(n.position.is_finite() and n.scale.x>0 and n.offset.y<0,"same foot anchoring "+str(n.name))
    if n.has_meta("point"):ck(n.get_meta("point") in m.points,"canonical pointer remains unchanged")
  ck(m==old,"no mutated map metadata "+id)
  scene.queue_free();await process_frame
 for key in ["motel-writing-desk","motel-bookcase","motel-bed","motel-key-rack","directorate-punch-clock","lab-bench","bureau-server-bank","bureau-filing-cabinet"]:
  ck(seen.has(key),"actual authored room consumes "+key)
 for family in ["motel","bureau"]:
  var open=Finish.styled_texture("recessed-"+family+"-north-open")
  var secured=Finish.styled_texture("recessed-"+family+"-north-secured")
  ck(open.resource_path.contains("detail-") and secured.resource_path.contains("detail-") and open.get_size()==secured.get_size(),"paired physical door open/secured exact extent "+family)
 var rack=manifest.filter(func(r):return r.asset=="detail-motel-key-rack.png")[0]
 ck(rack.canonicalHookCount==12 and rack.occupiedHooks==11 and rack.emptyHooks==1,"narrative-critical exact key rack")
 print("ROOM DETAIL checks ",count," failures ",fail);quit(1 if fail else 0)
