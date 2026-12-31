extends RefCounted
## Presentation only: an original transparent water-edge plate and native
## depth-sorted decorative sprites. Existing reference terrain/walk/door data
## must agree exactly with the admitted water mask. No collision or points.
const ROOT="res://assets/world/dressing/shoreline/"
const DATA="res://data/shoreline-art.json"
const CELL=24.0
static func install(world:Node2D,m:Dictionary,id:String)->Dictionary:
 var def=JSON.parse_string(FileAccess.get_file_as_string(DATA))
 if not def is Dictionary:return {}
 var r=def.get("maps",{}).get(id,{})
 if r.is_empty():return {}
 if r.dimensions.map(func(n):return int(n))!=[int(m.width),int(m.height)]:return {}
 var water=[]
 for i in range(m.tiles.size()):
  if "water" in str(m.tiles[i]):
   if m.walk[i]:return {}
   water.append(i)
 if water!=r.water_indices.map(func(n):return int(n)):return {}
 var terrain=world.get_node_or_null("OutdoorTerrain") as Sprite2D
 var objects=world.get_node_or_null("Objects") as Node2D
 if terrain==null or objects==null or terrain.texture==null:return {}
 if terrain.has_node("ShorelineFinish"):return {}
 var path=ROOT+str(r.floor_overlay)
 if not ResourceLoader.exists(path):return {}
 var art=load(path) as Texture2D
 if art==null or art.get_size()!=terrain.texture.get_size():return {}
 var plate=Sprite2D.new();plate.name="ShorelineFinish";plate.texture=art
 plate.centered=false;plate.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 plate.set_meta("decorative_only",true);terrain.add_child(plate)
 var count=0
 for p in r.placements:
  var cell=Vector2i(int(p.cell[0]),int(p.cell[1]))
  if not (cell.x>=0 and cell.x<int(m.width) and cell.y>=0 and cell.y<int(m.height)):continue
  if not int(cell.y*int(m.width)+cell.x) in water:continue
  var at=Vector2(float(p.foot[0]),float(p.foot[1]))
  if Vector2i(floori(at.x/CELL),floori(at.y/CELL))!=cell:continue
  var name=str(p.asset);var resource=ROOT+name+".png"
  if not ResourceLoader.exists(resource):continue
  var tex=load(resource) as Texture2D
  if tex==null:continue
  var prop=Sprite2D.new();var is_reed=name in ["shore-sedge","shore-cattails"]
  prop.name=("Tree_Shoreline_" if is_reed else "Shoreline_")+str(count)
  prop.texture=tex;prop.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  prop.position=at;prop.scale=Vector2.ONE*minf(float(p.width)/float(tex.get_width()),float(p.max_height)/float(tex.get_height()))
  prop.offset=Vector2(0,-float(tex.get_height())*.5);prop.flip_h=bool(p.flip_h)
  prop.set_meta("decorative_only",true);prop.set_meta("shoreline_cell",cell)
  objects.add_child(prop);count+=1
 return {"plate":plate,"props":count,"water_cells":water.size()}
