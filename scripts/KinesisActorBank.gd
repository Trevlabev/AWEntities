extends RefCounted
# Synchronized body, shader mask, details and accessory state for the existing
# recruit customization. NPC strips share this bounded presentation cache.
const PATH="res://data/kinesis-iii-vitalis.json"
const CELL=Vector2i(160,208)
const DIRS=["down","left","right","up"]
const LIMIT=12
static var definitions:Dictionary={}
static var textures:Dictionary={}
static var recent:Array[String]=[]
# Each active atlas has at most 32 immutable frame views. Evict with its sheet.
static var regions:Dictionary={}
static func data()->Dictionary:
 if definitions.is_empty():
  var a=JSON.parse_string(FileAccess.get_file_as_string(PATH))
  if a is Dictionary and a.get("schema",0)==1:definitions=a
 return definitions
static func cached_sheets()->int:return textures.size()
static func sheet(path:String)->Texture2D:
 if path.is_empty():return null
 if textures.has(path):
  recent.erase(path);recent.append(path);return textures[path]
 var t:Texture2D=null
 if ResourceLoader.exists(path):
  t=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_REUSE) as Texture2D
 elif path=="res://assets/vestigia/living/lena-step.png" and FileAccess.file_exists(path):
  # The exact binary title pack stores this authored PNG raw, rather than
  # imported. Only the known atlas is admitted; preserve normal loader/cache.
  var image=Image.new()
  if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK and image.get_size()==Vector2i(1280,208):
   t=ImageTexture.create_from_image(image)

 if t==null:return null
 while recent.size()>=LIMIT:
  var evicted=recent.pop_front()
  var prior:Texture2D=textures[evicted]
  regions.erase(prior.get_instance_id())
  textures.erase(evicted)
 recent.append(path);textures[path]=t;return t
static func layer_sheet(base:int,layer:String,action:String)->Texture2D:
 var a=data().get("recruit",{}).get(str(base),{}).get(layer,{}).get(action,{})
 return sheet(str(a.get("path","")))
static func region(t:Texture2D,row:int,col:int)->AtlasTexture:
 if t==null or row<0 or col<0 or col>=8:return null
 var r=Rect2i(Vector2i(col,row)*CELL,CELL)
 if not Rect2i(Vector2i.ZERO,Vector2i(t.get_size())).encloses(r):return null
 var id=t.get_instance_id()
 # Caller only receives immutable region views. No per-frame resource allocation.
 var key=Vector2i(col,row)
 if not regions.has(id):regions[id]={}
 var frames:Dictionary=regions[id]
 if not frames.has(key):
  var view=AtlasTexture.new();view.atlas=t;view.region=Rect2(r);view.filter_clip=true;frames[key]=view
 return frames[key]
static func recruit_frame(base:int,direction:String,action:String,index:int)->AtlasTexture:
 var row=DIRS.find(direction)
 return region(layer_sheet(base,"base",action),row,clampi(index,0,7))
static func recruit_index(base:int,action:String,elapsed:float,reduced=false)->int:
 var a=data().get("recruit",{}).get(str(base),{}).get("base",{}).get(action,{})
 if a.is_empty():return 0
 if reduced:return 0
 var i=maxi(0,floori(elapsed*float(a.fps)))
 return i%8 if a.loop else mini(i,7)
static func npc_frame(role:String,action:String,elapsed:float,reduced=false)->AtlasTexture:
 var a=data().get("npc",{}).get(role,{}).get(action,{})
 if a.is_empty():return null
 var i=0 if reduced else maxi(0,floori(elapsed*float(a.fps)))
 i=i%8 if a.loop else mini(i,7)
 return region(sheet(str(a.path)),0,i)

# Directional NPC locomotion uses actual travelled distance, not a restarted
# idle/step tween or any change to the authoritative world position.
static func npc_cycle_seconds(role:String,action:String)->float:
 var record=data().get("npc",{}).get(role,{}).get(action,{})
 return 8.0/maxf(1.0,float(record.get("fps",8)))
static func npc_walk_frame(role:String,direction:String,distance:float,reduced=false)->AtlasTexture:
 var r=data().get("npc_walk",{}).get(role,{})
 if reduced:return npc_frame(role,"idle",0.0,true)
 if r.is_empty():
  var step=data().get("npc",{}).get(role,{}).get("step",{})
  var stride=maxf(1.0,float(step.get("stride_world",36.0)))
  return npc_frame(role,"step",fposmod(maxf(0.0,distance)/stride,1.0)*npc_cycle_seconds(role,"step"),false)
 var row=DIRS.find(direction)
 if row<0:return null
 var phase=fposmod(maxf(0.0,distance)/maxf(1.0,float(r.stride_world)),1.0)
 return region(sheet(str(r.path)),row,mini(7,floori(phase*8.0)))

