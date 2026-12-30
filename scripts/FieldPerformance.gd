extends RefCounted
## Replace only the displayed front image, preserving the existing actor root,
## navigation, source art, current direction and collision. Atlas clips stream
## via one current texture per actor; the node owns and releases its reference.
static var _data:Dictionary={}
static func data()->Dictionary:
 if _data.is_empty():_data=JSON.parse_string(FileAccess.get_file_as_string("res://data/ethology-performance.json"))
 return _data
static func clear_actor(actor:Sprite2D):
 var n=actor.get_node_or_null("FieldPerformance")
 if n:
  n.hide();n.texture=null
 actor.self_modulate.a=1.0
static func display(actor:Sprite2D,id:String,clip:String,time:float,max_w:float,max_h:float)->bool:
 if not data().has(id) or not data()[id].has(clip) or actor.texture==null:
  clear_actor(actor);return false
 var spec=data()[id][clip];var path="res://assets/ethology/"+id+"/"+clip+".webp"
 if not ResourceLoader.exists(path):clear_actor(actor);return false
 var n=actor.get_node_or_null("FieldPerformance") as Sprite2D
 if n==null:
  n=Sprite2D.new();n.name="FieldPerformance";n.hframes=6;n.vframes=4;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;actor.add_child(n)
 if n.texture==null or n.texture.resource_path!=path:n.texture=load(path)
 var base=data()[id].idle.bounds
 var width=float(base[2])-float(base[0]);var height=float(base[3])-float(base[1])
 var scale_world=minf(max_w/width,max_h/height)
 # 96 px source cell; shared anchor (48,82). Child inverse scale
 # neutralizes native parent scaling but not the real root's position.
 n.scale=Vector2.ONE*scale_world/actor.scale
 n.position=Vector2.ZERO;n.offset=Vector2(0,-34.0)
 if actor.has_meta("specimen"):
  n.position.y=height*scale_world/(2.0*actor.scale.y)
 n.flip_h=actor.flip_h
 var count=int(maxf(0.0,time)*float(spec.fps))
 n.frame=count%24 if spec.loop else mini(count,23)
 n.show();actor.self_modulate.a=0.0;return true
static func cue(actor:Sprite2D,id:String,clip:String,now:float):
 if not data().has(id) or not data()[id].has(clip):return
 actor.set_meta("performance_cue",{"clip":clip,"at":now,"until":now+24.0/float(data()[id][clip].fps)})
static func tick(actor:Sprite2D,id:String,base:String,now:float,max_w:float,max_h:float,reduced:bool)->bool:
 if reduced:
  clear_actor(actor)
  if actor.has_meta("performance_cue"):actor.remove_meta("performance_cue")
  return false
 var cue_data:Dictionary=actor.get_meta("performance_cue",{})
 if not cue_data.is_empty() and now<float(cue_data.until):
  return display(actor,id,str(cue_data.clip),now-float(cue_data.at),max_w,max_h)
 return display(actor,id,base,now+actor.position.x*.03,max_w,max_h)
