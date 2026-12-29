extends Node2D
# Presentation only. No interaction, state or geometry changes.
const ROOT="res://assets/synthesis/atmos/"
static var manifest_cache:Dictionary={}
var incidence:Sprite2D
var elapsed:float=0.0
var reduced:bool=false
static func install(world:Node2D,map_id:String,world_size:Vector2,reduce:bool)->Node2D:
 var surface=world.get_node_or_null("ContinuousFloor")
 if surface==null:surface=world.get_node_or_null("OutdoorTerrain")
 if not surface is Sprite2D or surface.get_parent()!=world:return null
 if world.has_node("SynthesisLightfield"):return world.get_node("SynthesisLightfield")
 if manifest_cache.is_empty():
  var manifest=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
  if not manifest is Dictionary:return null
  manifest_cache=manifest
 var entry=manifest_cache.get("maps",{}).get(map_id,{})
 if entry.is_empty() or Vector2(entry.world_size[0],entry.world_size[1])!=world_size:return null
 var contact_path=ROOT+str(entry.contact)
 var incidence_path=ROOT+str(entry.incidence)
 if not ResourceLoader.exists(contact_path) or not ResourceLoader.exists(incidence_path):return null
 var contact=load(contact_path) as Texture2D
 var light=load(incidence_path) as Texture2D
 if contact==null or light==null or contact.get_size()!=Vector2(entry.raster_size[0],entry.raster_size[1]) or contact.get_size()!=light.get_size():return null
 var n=load("res://scripts/synthesis/Lightfield.gd").new()
 n.name="SynthesisLightfield"
 n.configure(contact,light,world_size,reduce)
 world.add_child(n)
 world.move_child(n,surface.get_index()+1)
 return n
func configure(contact:Texture2D,light:Texture2D,world_size:Vector2,reduce:bool):
 for tex in [contact,light]:
  var s=Sprite2D.new()
  s.centered=false
  s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
  s.texture=tex
  s.scale=world_size/tex.get_size()
  add_child(s)
  incidence=s
 set_reduced(reduce)
func set_reduced(value:bool):
 reduced=value
 if incidence!=null:incidence.modulate.a=1.0
func _process(delta:float):
 if reduced or incidence==null:return
 elapsed+=delta
 incidence.modulate.a=0.96+0.04*cos(elapsed*0.31)
