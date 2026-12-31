extends Node
# Add to the existing portrait TextureRect; never intercept advance or focus.
var portrait:TextureRect
var original:Texture2D
var sheet:Texture2D
var atlas:AtlasTexture
var sheet_pixels:Image
var isolated_frame:ImageTexture
var frame_index:int=-1
var elapsed:float=0.0
var reduced:bool=false
var expression_motion:bool=false
var frame_inset:int=0
var speech_label:Label
const CELL=256
const FPS=12.0
const FRAMES=32
# Three inherited Mara expression masters include the top of a second tile
# below the shoulders. Their authored life sheets retain a stretched tail.
# Crop in presentation only; do not destroy the original source or animation.
const MARA_FRAMING=["mara-concern","mara-relieved","mara-focused"]
static func framed_source(path:String)->bool:
 return path.begins_with("res://assets/cinematic/portraits/expressions/") and path.get_file().get_basename() in MARA_FRAMING
static func frame_static(target:TextureRect):
 if target==null or target.texture==null or target.has_meta("PortraitFramingApplied"):return
 var path=target.texture.resource_path
 if not framed_source(path):return
 var full=target.texture
 var size=full.get_size();var side=floorf(minf(size.x,size.y)*.875)
 var cropped=AtlasTexture.new();cropped.atlas=full;cropped.region=Rect2(Vector2((size.x-side)*.5,0),Vector2.ONE*side);cropped.filter_clip=true
 target.set_meta("AuthoredPortraitSource",path);target.set_meta("PortraitFramingApplied",true);target.texture=cropped

# Neighboring dialogue pages often alternate two faces. Keep just two
# immutable decoded sheets (maximum 32 MiB of RGBA pixels) in a bounded LRU.
# Each live frame is still an isolated texture and never mutates the source.
const SHEET_CACHE_LIMIT=2
static var sheet_cache:Dictionary={}
static var sheet_lru:Array[String]=[]
static func cached_sheet(path:String,expected:Vector2)->Dictionary:
 if sheet_cache.has(path):
  sheet_lru.erase(path);sheet_lru.append(path)
  return sheet_cache[path]
 var texture=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_REUSE) as Texture2D
 if texture==null or texture.get_size()!=expected:return {}
 var pixels=texture.get_image()
 if pixels!=null and pixels.is_compressed():pixels.decompress()
 if pixels==null or pixels.is_empty():return {}
 pixels.convert(Image.FORMAT_RGBA8)
 while sheet_lru.size()>=SHEET_CACHE_LIMIT:
  sheet_cache.erase(sheet_lru.pop_front())
 var record={"texture":texture,"pixels":pixels}
 sheet_cache[path]=record;sheet_lru.append(path)
 return record

static func attach(target:TextureRect, role:String, reduce:bool, root:String="res://assets/synthesis/persona", speech:Label=null) -> Node:
 if target == null or target.texture == null or role == "recruit":
  return null
 frame_static(target)
 if reduce:return null
 # Preserve explicit authored expression and existing neutral identity.
 var original_path=str(target.get_meta("AuthoredPortraitSource",target.texture.resource_path))
 var expression=original_path.begins_with("res://assets/cinematic/portraits/expressions/"+role+"-")
 if not expression and original_path != "res://assets/cinematic/portraits/"+role+".webp":
  return null
 var path=root+"/"+original_path.get_file().get_basename()+"-life.webp" if expression else root+"/"+role+"-neutral-life.webp"
 if expression:path=root+"/expressions/"+original_path.get_file().get_basename()+"-life.webp"
 if not ResourceLoader.exists(path):
  return null
 var entry=cached_sheet(path,Vector2(2048,2048 if expression else 1024))
 if entry.is_empty():return null
 var t:Texture2D=entry.texture
 var instance=load("res://scripts/synthesis/PersonaMotion.gd").new()
 target.add_child(instance)
 instance.expression_motion=expression;instance.speech_label=speech
 instance.frame_inset=16 if framed_source(original_path) else 0
 target.set_meta("AuthoredPortraitSource",original_path)
 instance.configure(target,t,reduce,entry.pixels)
 return instance

func configure(target:TextureRect, texture_sheet:Texture2D, reduce:bool=false, decoded:Image=null) -> void:
 portrait=target
 original=target.texture
 sheet=texture_sheet
 atlas=AtlasTexture.new()
 atlas.atlas=sheet
 atlas.filter_clip=true
 # Isolate each authored face frame. TextureRect COVERED + scaled UI can
 # sample adjacent atlas rows (a second face at the bottom of the card).
 sheet_pixels=decoded
 if sheet_pixels==null:
  sheet_pixels=sheet.get_image()
  if sheet_pixels!=null and sheet_pixels.is_compressed():sheet_pixels.decompress()
  if sheet_pixels!=null:sheet_pixels.convert(Image.FORMAT_RGBA8)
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
 if n==frame_index and portrait.texture==isolated_frame:return
 if sheet_pixels==null or sheet_pixels.is_empty():
  portrait.texture=original
  return
 var region=Rect2i(atlas.region)
 if frame_inset>0:
  region.position.x+=frame_inset;region.size=Vector2i(CELL-frame_inset*2,CELL-frame_inset*2)
 var frame=sheet_pixels.get_region(region)
 if frame.is_empty():
  portrait.texture=original
  return
 if isolated_frame==null:isolated_frame=ImageTexture.create_from_image(frame)
 else:isolated_frame.update(frame)
 frame_index=n
 portrait.texture=isolated_frame
 portrait.set_meta("PortraitFrame",n)
 portrait.set_meta("PortraitSpeaking",expression_motion and n>=FRAMES)

func _process(delta:float) -> void:
 seek(elapsed+delta)

func set_reduced(value:bool) -> void:
 reduced=value
 set_process(not value)
 if value and is_instance_valid(portrait):
  portrait.texture=original
 elif not value:
  frame_index=-1
  seek(elapsed)
