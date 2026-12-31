extends RefCounted
# Presentation only. The native State owns every ritual mutation.
const PATH="res://data/direct-witness-motion.json"
static var definitions:Dictionary={}
static var sheets:Dictionary={}
static var frames:Dictionary={}
static func data()->Dictionary:
 if definitions.is_empty():
  var raw=JSON.parse_string(FileAccess.get_file_as_string(PATH))
  if raw is Dictionary and raw.get("schema")==1:definitions=raw.get("species",{})
 return definitions
static func frame(species:String,index:int)->AtlasTexture:
 var row=data().get(species,{})
 if row.is_empty() or index<0 or index>=int(row.frames):return null
 var key=species+":"+str(index)
 if frames.has(key):return frames[key]
 var path=str(row.path);var t=sheets.get(species) as Texture2D
 if t==null:
  if not ResourceLoader.exists(path):return null
  t=ResourceLoader.load(path,"Texture2D") as Texture2D
  if t==null:return null
  sheets[species]=t
 var cell=Vector2i(int(row.cell[0]),int(row.cell[1]))
 var region=Rect2i(Vector2i(index%int(row.columns),index/int(row.columns))*cell,cell)
 if not Rect2i(Vector2i.ZERO,Vector2i(t.get_size())).encloses(region):return null
 var result=AtlasTexture.new();result.atlas=t;result.region=Rect2(region);result.filter_clip=true;frames[key]=result
 return result
static func attach(node:TextureRect,species:String,action:String="idle",reduced:bool=false)->bool:
 if not is_instance_valid(node):return false
 var row=data().get(species,{})
 if row.is_empty():return false
 if reduced or not row.actions.has(action):action="idle"
 var record=row.actions[action];var sequence:Array=record.frames
 if sequence.is_empty():return false
 var initial=frame(species,int(sequence[0]))
 if initial==null:return false
 node.texture=initial;node.set_meta("RitualMotionAction",action)
 if node.has_meta("RitualMotionTween"):
  var old=node.get_meta("RitualMotionTween")
  if old is Tween and old.is_valid():old.kill()
  node.remove_meta("RitualMotionTween")
 if reduced or not node.is_inside_tree():return true
 var duration:float=float(sequence.size())/float(record.fps)
 var tween=node.create_tween()
 if record.loop:tween.set_loops()
 tween.tween_method(func(time:float):
  if not is_instance_valid(node):return
  var i=mini(sequence.size()-1,floori(time*float(record.fps)))
  var art=frame(species,int(sequence[i]))
  if art!=null:node.texture=art
  ,0.0,maxf(.001,duration-.001),duration)
 if not record.loop:
  tween.tween_callback(func():
   if is_instance_valid(node):
    node.remove_meta("RitualMotionTween")
    attach(node,species,"idle",false))
 node.set_meta("RitualMotionTween",tween)
 return true
