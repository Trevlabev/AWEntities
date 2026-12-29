extends SceneTree
const Composition=preload("res://scripts/WorldComposition.gd")
const AstralTopology=preload("res://scripts/AstralTopology.gd")
const DarkTopology=preload("res://scripts/DarkTopology.gd")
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
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/realm-scenery-manifest.json"))
 var traversal=JSON.parse_string(FileAccess.get_file_as_string("res://data/traversal.json"))
 ck(manifest.mapLayers.size()==12,"all existing dimensional locations independently composed")
 for row in manifest.mapLayers:
  var id=str(row.map);var m=d.maps[id];var old=m.duplicate(true)
  var scene=load("res://scenes/Map_"+id+".tscn").instantiate();root.add_child(scene)
  var comp=Composition.new();comp.configure(scene,m,id,profiles[id]);scene.add_child(comp)
  var layer=scene.get_node_or_null("FloorDetails/RealmScenery") as Sprite2D
  ck(layer!=null and layer.texture.resource_path.ends_with(str(row.asset).get_file()),"native art layer wired "+id)
  if layer==null:continue
  ck(layer.get_meta("decorative_only",false) and layer.get_child_count()==0,"presentation only "+id)
  ck(layer.texture.get_size()*layer.scale==Vector2(m.width*24,m.height*24),"exact scene extent "+id)
  var image=layer.texture.get_image()
  var protected={}
  for y in range(int(m.height)):
   for x in range(int(m.width)):
    if m.walk[y*int(m.width)+x]:protected[Vector2i(x,y)]=true
  for t in traversal.values():
   if t.map==id:
    for cell in t.cells:protected[Vector2i(cell[0],cell[1])]=true
  if id=="astral_gallery":
   for v in AstralTopology.BRIDGE:protected[v]=true
  if id=="dark_underpass":
   for v in DarkTopology.BRIDGE:protected[v]=true
  for point in m.points+m.doors:protected[Vector2i(point.x,point.y)]=true
  var clear=true
  for v in protected:
   for q in [Vector2i(0,0),Vector2i(24,24),Vector2i(47,47),Vector2i(0,47),Vector2i(47,0)]:
    if image.get_pixelv(v*48+q).a>0.01:clear=false
  ck(clear,"imported alpha leaves all actual/future paths and points clear "+id)
  ck(m==old,"no map authority mutation "+id)
  scene.queue_free();await process_frame
 print("REALM SCENERY ",count," checks, ",fail," failures");quit(1 if fail else 0)
