extends Sprite2D
# Bounded, presentation-only animation. Callers admit events from State;
# assets never imply interaction, authorize action or mutate a record.
const DB="res://data/kinesis-iii-overlays.json"
const LIMIT=10
static var definitions:Dictionary={}
static var sheets:Dictionary={}
static var recent:Array[String]=[]
var record:Dictionary={}
var elapsed=0.0
var reduced=false
var extent=120.0
var frame_size=Vector2.ZERO
var index=-1
var keep=false
static func records()->Dictionary:
 if definitions.is_empty():
  var d=JSON.parse_string(FileAccess.get_file_as_string(DB))
  if d is Dictionary and int(d.get("schema",0))==1:definitions=d
 return definitions
static func sheet(path:String)->Texture2D:
 if sheets.has(path):
  recent.erase(path);recent.append(path);return sheets[path]
 if not ResourceLoader.exists(path):return null
 var t=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
 if t==null:return null
 while recent.size()>=LIMIT:sheets.erase(recent.pop_front())
 recent.append(path);sheets[path]=t;return t
func configure(group:String,key:String,reduce:bool,visual_extent:float)->bool:
 record=records().get(group,{}).get(key,{})
 if record.is_empty():return false
 var t=sheet(str(record.path))
 if t==null:return false
 reduced=reduce;extent=visual_extent;elapsed=0;index=-1;keep=group=="props"
 frame_size=Vector2(record.crop[2],record.crop[3])
 if minf(frame_size.x,frame_size.y)<=0:return false
 var frame=AtlasTexture.new();frame.atlas=t;frame.filter_clip=true;texture=frame
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 scale=Vector2.ONE*(extent/maxf(frame_size.x,frame_size.y))
 name="KinesisMotion_"+key.replace("--","_").replace("-","_")
 update_frame()
 return index>=0
func update_frame():
 if record.is_empty() or texture==null:return
 var n=int(record.frames)
 var i=int(record.impact) if reduced else maxi(0,floori(elapsed*float(record.fps)))
 i=i%n if record.loop else mini(i,n-1)
 if i==index:return
 var cell=Vector2i(int(record.cell[0]),int(record.cell[1]))
 var offset=Vector2i(i%int(record.columns),i/int(record.columns))*cell
 var crop=record.crop
 var rect=Rect2i(offset+Vector2i(int(crop[0]),int(crop[1])),Vector2i(int(crop[2]),int(crop[3])))
 var t=texture as AtlasTexture
 if not Rect2i(Vector2i.ZERO,Vector2i(t.atlas.get_size())).encloses(rect):return
 t.region=Rect2(rect);index=i
func _process(delta:float):
 elapsed+=delta;update_frame()
 if not keep and not record.is_empty():
  var duration=float(record.frames)/float(record.fps)
  if elapsed>duration+.12:queue_free()
