extends RefCounted
# Authored finite atlas playback. No game state, receipts, or transitions.
const ROOT="res://assets/manifestation/"
const PORTAL=preload("res://scripts/AttendancePortal.gdshader")
const CLIPS={
 "independent-trace":{"asset":"independent-trace.png","frames":36,"cols":6,"cell":Vector2i(240,180),"stride":Vector2i(244,184)},
 "switch-examine":{"asset":"switch-examine.png","frames":36,"cols":8,"cell":Vector2i(240,240),"stride":Vector2i(244,244)},
 "switch-socket":{"asset":"switch-socket.png","frames":48,"cols":8,"cell":Vector2i(240,240),"stride":Vector2i(244,244)},
 "switch-ready":{"asset":"switch-ready.png","frames":36,"cols":8,"cell":Vector2i(240,240),"stride":Vector2i(244,244)}
}
static func frame_of(atlas:Texture2D,row:Dictionary,i:int)->AtlasTexture:
 if atlas==null or i<0 or i>=int(row.frames):return null
 var col=i%int(row.cols);var line=floori(float(i)/float(row.cols))
 var rect=Rect2i(Vector2i(col,line)*Vector2i(row.stride)+Vector2i(2,2),Vector2i(row.cell))
 if not Rect2i(Vector2i.ZERO,Vector2i(atlas.get_size())).encloses(rect):return null
 var result=AtlasTexture.new();result.atlas=atlas;result.region=Rect2(rect);result.filter_clip=true;return result
static func attach(parent:Control,key:String,pos:Vector2,extent:Vector2,reduced:bool)->TextureRect:
 if not CLIPS.has(key):return null
 var row=CLIPS[key];var atlas=load(ROOT+str(row.asset)) as Texture2D
 if atlas==null:return null
 var node=TextureRect.new();node.name="ManifestationClip";node.set_meta("clip",key);node.mouse_filter=Control.MOUSE_FILTER_IGNORE
 node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;node.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 parent.add_child(node);node.position=pos;node.size=extent
 var count=int(row.frames);var initial=count-1 if reduced else 0
 node.texture=frame_of(atlas,row,initial);node.set_meta("frame",initial)
 if not reduced:
  var tween=node.create_tween()
  tween.tween_method(func(v:float):
   if not is_instance_valid(node):return
   var i=clampi(floori(v),0,count-1)
   if i==int(node.get_meta("frame",-1)):return
   node.texture=frame_of(atlas,row,i);node.set_meta("frame",i)
  ,0.0,float(count-1)+.5,float(count)/12.0)
 return node
static func portal_material(reduced:bool,progress:float=0.0)->ShaderMaterial:
 var m=ShaderMaterial.new();m.shader=PORTAL;m.set_shader_parameter("reduced_motion",reduced);m.set_shader_parameter("aperture",progress);m.set_shader_parameter("phase",0.0);return m
static func portal_card(parent:Control,pos:Vector2,extent:Vector2,reduced:bool,delay:float=0.0)->TextureRect:
 var tex=load(ROOT+"attendance-breach.png") as Texture2D
 if tex==null:return null
 var n=TextureRect.new();n.name="BreachIllustration";n.texture=tex;n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 parent.add_child(n);n.position=pos;n.size=extent
 var mat=portal_material(reduced,1.0 if reduced else 0.0);n.material=mat
 if not reduced:
  var tw=n.create_tween();tw.tween_interval(delay);tw.tween_method(func(v:float):mat.set_shader_parameter("aperture",v);mat.set_shader_parameter("phase",v*2.0),0.0,1.0,.88).set_trans(Tween.TRANS_SINE)
 return n
