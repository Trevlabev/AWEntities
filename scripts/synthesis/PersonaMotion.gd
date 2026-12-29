extends Node
# Add to the existing portrait TextureRect; never intercept advance or focus.
var portrait:TextureRect
var original:Texture2D
var sheet:Texture2D
var atlas:AtlasTexture
var elapsed:float=0.0
var reduced:bool=false
var expression_motion:bool=false
var speech_label:Label
const CELL=256
const FPS=12.0
const FRAMES=32

static func attach(target:TextureRect, role:String, reduce:bool, root:String="res://assets/synthesis/persona", speech:Label=null) -> Node:
 if target == null or target.texture == null or reduce or role == "recruit":
  return null
 # Preserve explicit authored expression and existing neutral identity.
 var original_path=target.texture.resource_path
 var expression=original_path.begins_with("res://assets/cinematic/portraits/expressions/"+role+"-")
 if not expression and original_path != "res://assets/cinematic/portraits/"+role+".webp":
  return null
 var path=root+"/"+original_path.get_file().get_basename()+"-life.webp" if expression else root+"/"+role+"-neutral-life.webp"
 if expression:path=root+"/expressions/"+original_path.get_file().get_basename()+"-life.webp"
 if not ResourceLoader.exists(path):
  return null
 var t=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
 if t == null or t.get_size()!=Vector2(2048,2048 if expression else 1024):
  return null
 var instance=load("res://scripts/synthesis/PersonaMotion.gd").new()
 target.add_child(instance)
 instance.expression_motion=expression;instance.speech_label=speech
 target.set_meta("AuthoredPortraitSource",original_path)
 instance.configure(target,t,reduce)
 return instance

func configure(target:TextureRect, texture_sheet:Texture2D, reduce:bool=false) -> void:
 portrait=target
 original=target.texture
 sheet=texture_sheet
 atlas=AtlasTexture.new()
 atlas.atlas=sheet
 atlas.filter_clip=true
 set_reduced(reduce)
 if not reduce:
  seek(0.0)

func seek(seconds:float) -> void:
 if not is_instance_valid(portrait) or reduced or atlas == null:return
 elapsed=maxf(0.0,seconds)
 var n=posmod(floori(elapsed*FPS),FRAMES)
 if expression_motion and is_instance_valid(speech_label) and speech_label.visible_ratio<1.0:
  n+=FRAMES
 atlas.region=Rect2((n%8)*CELL,floori(float(n)/8.0)*CELL,CELL,CELL)
 portrait.texture=atlas

func _process(delta:float) -> void:
 seek(elapsed+delta)

func set_reduced(value:bool) -> void:
 reduced=value
 set_process(not value)
 if value and is_instance_valid(portrait):
  portrait.texture=original
 elif not value:
  seek(elapsed)
