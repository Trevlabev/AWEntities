extends RefCounted
## Replace only the displayed front image, preserving the existing actor root,
## navigation, source art, current direction and collision. Atlas clips stream
## via one current texture per actor; the node owns and releases its reference.
static var _data:Dictionary={}
static var _kinesis:Dictionary={}
static func kinesis_data()->Dictionary:
 if _kinesis.is_empty():
  var src=JSON.parse_string(FileAccess.get_file_as_string("res://data/field-kinesis-presentation.json"))
  if src is Dictionary:_kinesis=src.get("species",{})
 return _kinesis
static func supports(id:String)->bool:
 return data().has(id) or kinesis_data().has(id)
static func kinesis_frame(bank,id:String,side:String,clip:String,elapsed:float,reuse:AtlasTexture=null)->AtlasTexture:
 if bank==null:return null
 var spec=kinesis_data().get(id,{})
 var cue=spec.get("clips",{}).get(clip,{})
 if cue.is_empty():return null
 var view=spec.get("views",{}).get(side,{})
 if view.is_empty():return null
 var action=str(cue.action)
 var row=bank.action_record(id,side,action)
 if row.is_empty():return null
 var atlas=bank.sheet(str(row.path))
 if atlas==null:return null
 var i=bank.frame_index_for_record(row,elapsed*float(cue.speed))
 var cell=Vector2i(int(row.cell[0]),int(row.cell[1]))
 var c=view.crop
 var origin=Vector2i(i%int(row.columns),i/int(row.columns))*cell
 var box=Rect2i(origin+Vector2i(int(c[0]),int(c[1])),Vector2i(int(c[2]),int(c[3])))
 if not Rect2i(Vector2i.ZERO,Vector2i(atlas.get_size())).encloses(box):return null
 var frame=AtlasTexture.new() if reuse==null else reuse
 if frame.atlas!=atlas:frame.atlas=atlas
 if frame.region!=Rect2(box):frame.region=Rect2(box)
 frame.filter_clip=true
 return frame
static func display_kinesis(actor:Sprite2D,bank,id:String,side:String,clip:String,time:float,max_w:float,max_h:float)->bool:
 if actor.texture==null or absf(actor.scale.x)<.0001 or absf(actor.scale.y)<.0001:clear_actor(actor);return false
 var n=actor.get_node_or_null("FieldKinesisPerformance") as Sprite2D
 var previous_frame=n.texture as AtlasTexture if n!=null else null
 var frame=kinesis_frame(bank,id,side,clip,time,previous_frame)
 if frame==null:clear_actor(actor);return false
 var previous=actor.get_node_or_null("FieldPerformance")
 if previous:previous.hide();previous.texture=null
 var fx=actor.get_node_or_null("FieldAccent")
 if fx:fx.hide();fx.texture=null
 if n==null:
  n=Sprite2D.new();n.name="FieldKinesisPerformance";n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;actor.add_child(n)
 var bounds=kinesis_data()[id].scale_bounds
 var scale_world=minf(max_w/float(bounds[0]),max_h/float(bounds[1]))
 n.scale=Vector2.ONE*scale_world/actor.scale
 var src_height=frame.region.size.y
 n.position=Vector2.ZERO;n.offset=Vector2(0,-src_height*.5)
 if actor.has_meta("specimen"):n.position.y=src_height*scale_world/(2.0*actor.scale.y)
 n.flip_h=bool(actor.get_meta("field_motion_flip",actor.flip_h))
 n.texture=frame;n.set_meta("field_species",id);n.set_meta("field_side",side);n.set_meta("field_action",clip)
 n.show();actor.self_modulate.a=0.0
 return true
static func data()->Dictionary:
 if _data.is_empty():_data=JSON.parse_string(FileAccess.get_file_as_string("res://data/ethology-performance.json"))
 return _data
static func clear_actor(actor:Sprite2D):
 var n=actor.get_node_or_null("FieldPerformance")
 if n:
  n.hide();n.texture=null
 var fx=actor.get_node_or_null("FieldAccent")
 if fx:fx.hide();fx.texture=null
 var authored=actor.get_node_or_null("FieldKinesisPerformance")
 if authored:authored.hide();authored.texture=null
 actor.self_modulate.a=1.0
static func display(actor:Sprite2D,id:String,clip:String,time:float,max_w:float,max_h:float)->bool:
 if not data().has(id) or not data()[id].has(clip) or actor.texture==null:
  clear_actor(actor);return false
 var spec=data()[id][clip];var path="res://assets/ethology/"+id+"/"+clip+".webp"
 var n=actor.get_node_or_null("FieldPerformance") as Sprite2D
 if n==null or n.texture==null or n.texture.resource_path!=path:
  # Only inspect and load an asset when the actual displayed sheet changes.
  if not ResourceLoader.exists(path):clear_actor(actor);return false
  var sheet=load(path) as Texture2D
  if sheet==null:clear_actor(actor);return false
  if n==null:
   n=Sprite2D.new();n.name="FieldPerformance";n.hframes=6;n.vframes=4;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;actor.add_child(n)
  n.texture=sheet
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
 n.show();actor.self_modulate.a=0.0
 var accent=actor.get_node_or_null("FieldAccent") as Sprite2D
 if clip=="bleed":
  var fx_path="res://assets/ethology/accents/"+str(data()[id].get("_accent",""))+".webp"
  if ResourceLoader.exists(fx_path):
   if accent==null:
    accent=Sprite2D.new();accent.name="FieldAccent";accent.show_behind_parent=true;accent.hframes=6;accent.vframes=4;accent.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;actor.add_child(accent)
   if accent.texture==null or accent.texture.resource_path!=fx_path:accent.texture=load(fx_path)
   accent.scale=n.scale*1.15;accent.offset=n.offset;accent.position=n.position;accent.frame=n.frame;accent.modulate.a=.52*sin(float(n.frame)/23.0*PI);accent.show()
 elif accent:accent.hide();accent.texture=null
 return true
static func cue(actor:Sprite2D,id:String,clip:String,now:float):
 var authored=kinesis_data().get(id,{}).get("clips",{}).get(clip,{})
 if not authored.is_empty():
  actor.set_meta("performance_cue",{"species":id,"clip":clip,"at":now,"until":now+float(authored.duration)});return
 if not data().has(id) or not data()[id].has(clip):return
 actor.set_meta("performance_cue",{"species":id,"clip":clip,"at":now,"until":now+24.0/float(data()[id][clip].fps)})
static func tick(actor:Sprite2D,id:String,base:String,now:float,max_w:float,max_h:float,reduced:bool,bank=null,side:String="front")->bool:
 if reduced:
  clear_actor(actor)
  if actor.has_meta("performance_cue"):actor.remove_meta("performance_cue")
  return false
 var cue_data:Dictionary=actor.get_meta("performance_cue",{})
 var current=base
 var elapsed=now+actor.position.x*.03
 if not cue_data.is_empty() and cue_data.get("species",id)==id and now<float(cue_data.until):
  current=str(cue_data.clip);elapsed=now-float(cue_data.at)
 if kinesis_data().has(id):
  return display_kinesis(actor,bank,id,side,current,elapsed,max_w,max_h)
 var authored=actor.get_node_or_null("FieldKinesisPerformance")
 if authored:authored.hide();authored.texture=null
 return display(actor,id,current,elapsed,max_w,max_h)


# Existing authored field reading is the explicit observation/display cue.
# Keep native record, silhouette and all existing read/approach controls.
static func panel_display(view:TextureRect,id:String,reduced:bool,bank=null)->bool:
 if not reduced and kinesis_data().has(id) and bank!=null:
  var frame=kinesis_frame(bank,id,"front","display",0.0)
  if frame==null:return false
  var original=view.texture
  var duration=float(kinesis_data()[id].clips.display.duration)
  view.texture=frame;view.set_meta("FieldKinesisObservation",id)
  var t=view.create_tween()
  t.tween_method(func(elapsed:float):
   if is_instance_valid(view):
    var next=kinesis_frame(bank,id,"front","display",elapsed,frame)
    if next!=null:view.texture=next
  ,0.0,duration,duration)
  t.tween_callback(func():
   if is_instance_valid(view):view.texture=original;view.remove_meta("FieldKinesisObservation"))
  return true
 if reduced or not data().has(id) or not data()[id].has("display"):return false
 var path="res://assets/ethology/"+id+"/display.webp"
 if not ResourceLoader.exists(path):return false
 var sheet=load(path) as Texture2D
 if sheet==null:return false
 var original=view.texture
 var frame=AtlasTexture.new();frame.atlas=sheet;frame.region=Rect2(0,0,96,96);frame.filter_clip=true;view.texture=frame
 var t=view.create_tween()
 t.tween_method(func(progress:float):
  if is_instance_valid(view):
   var k=mini(23,int(progress*24.0));frame.region=Rect2((k%6)*96,int(k/6)*96,96,96)
 ,0.0,1.0,24.0/float(data()[id].display.fps))
 t.tween_callback(func():
  if is_instance_valid(view):view.texture=original)
 return true
