extends RefCounted
# Presentation-only, lazily decoded original KINESIS III sheets. All mechanics,
# actor ownership, visibility and event admission remain in existing State/Main.
const MANIFEST="res://data/kinesis-iii-anima.json"
const MAX_SHEETS=8
var profiles:Dictionary={}
var sheets:Dictionary={}
var recent:Array[String]=[]
# Immutable crop views live with the eight owned sheets. Actors may still
# retain a view after eviction; ResourceLoader REUSE preserves its atlas.
var frame_views:Dictionary={}
func _init():
 var data=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
 if data is Dictionary and data.get("schema",0)==1 and data.get("species",{}) is Dictionary:profiles=data.species
func action_record(id:String,side:String,action:String)->Dictionary:
 var available=profiles.get(id,{}).get("views",{}).get(side,{}).get("actions",{})
 var row=available.get(action,{})
 if not row.is_empty() and available.has("prior_"+action) and not ResourceLoader.exists(str(row.get("path",""))):return available["prior_"+action]
 return row
func has_motion(id:String,side:String,action:String)->bool:
 var a=action_record(id,side,action)
 return not a.is_empty() and ResourceLoader.exists(str(a.path))
func cached_sheets()->int:return sheets.size()
# Cinematic gesture phases are normalized independently of their duration.
# Convert to real atlas time, not "one second" for every authored action.
func progress_seconds(id:String,side:String,action:String,progress:float)->float:
 var a=action_record(id,side,action)
 if a.is_empty():return clampf(progress,0.0,.9999)
 return clampf(progress,0.0,.9999)*float(a.frames)/maxf(.001,float(a.fps))
func frame_index(id:String,side:String,action:String,elapsed:float,reduced=false)->int:
 return frame_index_for_record(action_record(id,side,action),elapsed,reduced)
static func frame_index_for_record(a:Dictionary,elapsed:float,reduced=false)->int:
 if a.is_empty():return -1
 if reduced:return 0
 var n=int(a.frames)
 var i=maxi(0,floori(elapsed*float(a.fps)))
 return i%n if a.loop else mini(i,n-1)
func sheet(path:String)->Texture2D:
 if sheets.has(path):
  recent.erase(path);recent.append(path);return sheets[path]
 if not ResourceLoader.exists(path):return null
 var texture=ResourceLoader.load(path,"Texture2D",ResourceLoader.CACHE_MODE_REUSE) as Texture2D
 if texture==null:return null
 while recent.size()>=MAX_SHEETS:
  var evicted=recent.pop_front()
  var prior:Texture2D=sheets[evicted]
  frame_views.erase(prior.get_instance_id())
  sheets.erase(evicted)
 recent.append(path);sheets[path]=texture
 return texture
func frame(id:String,side:String,action:String,elapsed:float,reduced=false)->AtlasTexture:
 var a=action_record(id,side,action)
 if a.is_empty():return null
 var t=sheet(str(a.path))
 if t==null:return null
 var i=frame_index_for_record(a,elapsed,reduced)
 # Reuse explicitly ordered canonical poses from composite sheets. The
 # logical action clock remains independent of the physical atlas cell.
 if a.has("frame_sequence"):
  var sequence=a.frame_sequence
  if not sequence is Array or i<0 or i>=sequence.size():return null
  i=int(sequence[i])
  if i<0:return null
 var crop=profiles[id].views[side].crop
 var size=Vector2i(int(a.cell[0]),int(a.cell[1]))
 var origin=Vector2i(i%int(a.columns),i/int(a.columns))*size
 var rect=Rect2i(origin+Vector2i(int(crop[0]),int(crop[1])),Vector2i(int(crop[2]),int(crop[3])))
 if rect.size.x<=0 or rect.size.y<=0 or not Rect2i(Vector2i.ZERO,Vector2i(t.get_size())).encloses(rect):return null
 var atlas_id=t.get_instance_id()
 if not frame_views.has(atlas_id):frame_views[atlas_id]={}
 var views:Dictionary=frame_views[atlas_id]
 if not views.has(rect):
  var atlas=AtlasTexture.new();atlas.atlas=t;atlas.region=Rect2(rect);atlas.filter_clip=true;views[rect]=atlas
 return views[rect]
func reset():
 frame_views.clear();sheets.clear();recent.clear()
