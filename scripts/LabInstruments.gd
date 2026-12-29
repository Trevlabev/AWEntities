extends RefCounted
## Physical presentation only. The existing map defines these three obstacle cells.
const ROOT="res://assets/world/dressing/"
const BANKS=[
 ["Obstacle_0","finish-terminal-bank.png","lab-memetic-terminal"],
 ["Obstacle_1","finish-terminal-bank.png","lab-patterned-terminal"],
 ["Obstacle_2","detail-bureau-server-bank.png","lab-astral-terminal"]
]
static func project(objects:Node,state):
 if state.g.map!="lab":return
 for row in BANKS:
  var n=objects.get_node_or_null(row[0]) as Sprite2D
  if not is_instance_valid(n) or n.texture==null:continue
  var path=ROOT+row[2]+".png"
  if n.texture.resource_path==path:continue
  if n.texture.resource_path!=ROOT+row[1] or not ResourceLoader.exists(path):continue
  var art=load(path) as Texture2D
  if art==null or art.get_width()<=0 or art.get_height()<=0:continue
  # Common workstation envelope; the third bank sheds the old 60-high silhouette.
  # All foot anchors, obstacle ownership and collision remain untouched.
  n.texture=art;n.scale=Vector2.ONE*minf(53.0/art.get_width(),37.4/art.get_height())
  n.offset=Vector2(0,-art.get_height()*.5);n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  n.set_meta("lab_instrument",row[2])
