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
 if not ResourceLoader.exists(path):return null
 var t=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
 if t==null:return null
 while recent.size()>=LIMIT:textures.erase(recent.pop_front())
 recent.append(path);textures[path]=t;return t
static func layer_sheet(base:int,layer:String,action:String)->Texture2D:
 var a=data().get("recruit",{}).get(str(base),{}).get(layer,{}).get(action,{})
 return sheet(str(a.get("path","")))
static func region(t:Texture2D,row:int,col:int)->AtlasTexture:
 if t==null or row<0 or col<0 or col>=8:return null
 var r=Rect2i(Vector2i(col,row)*CELL,CELL)
 if not Rect2i(Vector2i.ZERO,Vector2i(t.get_size())).encloses(r):return null
 var view=AtlasTexture.new();view.atlas=t;view.region=Rect2(r);view.filter_clip=true;return view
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
