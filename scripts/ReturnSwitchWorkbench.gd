extends "res://scripts/RitualWorkbench.gd"
## Real Blender-rendered apparatus. Each atlas cell is a separate physical pose.
## Drafts animate the actual ticket, retaining jaws, two independent dials and
## canonical lever. The independent test lamp is never lit by this presenter.
const PATH="res://assets/cinematic/ritual-switch-3d/"
const INDEX="res://data/return-switch-physical.json"
const MODEL_TOOLS=["inscribe","anchor","attune","seal"]
const OVERVIEW=Rect2(5,7,150,145)
const DETAIL=Rect2(178,17,111,106)
const FALLBACK_OFFSET=Vector2(165,20)
var projection:Dictionary={}
var sheets:Dictionary={}
var main_drag:bool=false
static func available()->bool:
 if not FileAccess.file_exists(INDEX):return false
 for id in ["inscribe","anchor","seal","attune_base","dial0","dial1"]:
  if not ResourceLoader.exists(PATH+id+".webp") and not FileAccess.file_exists(PATH+id+".webp"):return false
 return true
func configure(d:Dictionary,low:bool=false):
 super.configure(d,low)
 var parsed=JSON.parse_string(FileAccess.get_file_as_string(INDEX))
 if parsed is Dictionary:projection=parsed
 accessibility_name="Return Switch examination. Operate the rendered mechanical apparatus."
func tex(id:String)->Texture2D:
 if sheets.has(id):return sheets[id]
 var path=PATH+id+".webp"
 var t:Texture2D=null
 if ResourceLoader.exists(path):t=ResourceLoader.load(path) as Texture2D
 if t==null and FileAccess.file_exists(path):
  var raw=Image.load_from_file(path)
  if raw!=null and not raw.is_empty():t=ImageTexture.create_from_image(raw)
 if t!=null:sheets[id]=t
 return t
func _cell(frame:int)->Rect2:
 var c=Vector2(float(projection.cell[0]),float(projection.cell[1]))
 var stride=Vector2(float(projection.stride[0]),float(projection.stride[1]))
 var pad=float(projection.padding)
 return Rect2(Vector2(frame%3,frame/3)*stride+Vector2.ONE*pad,c)
func _frame(v:float)->int:return clampi(roundi(v*8.0),0,8)
func _atlas(id:String,frame:int,dest:Rect2,crop:Rect2=Rect2(0,0,1,1)):
 var t=tex(id)
 if t==null:return
 var source=Rect2(Vector2.ZERO,t.get_size()) if id=="attune_base" else _cell(frame)
 source=Rect2(source.position+source.size*crop.position,source.size*crop.size)
 draw_texture_rect_region(t,dest,source)
func _current_stage()->String:
 if tool in MODEL_TOOLS:return tool
 var step=int(details.get("step",0))
 return ["inscribe","anchor","attune","seal"][clampi(step,0,3)]
func _apparatus(dest:Rect2,crop:Rect2=Rect2(0,0,1,1)):
 var stage=_current_stage()
 if stage=="attune":
  _atlas("attune_base",0,dest,crop)
  _atlas("dial0",_frame(values.x if tool=="attune" else .65),dest,crop)
  _atlas("dial1",_frame(values.y if tool=="attune" else .65),dest,crop)
 else:_atlas(stage,_frame(values.x if tool==stage else 0),dest,crop)
func _projected(stage:String,at:float)->Vector2:
 var path:Array=projection.get("actions",{}).get(stage,[])
 if path.size()<2:return Vector2(.5,.5)
 var a=Vector2(path[0][0],path[0][1]);var b=Vector2(path[-1][0],path[-1][1])
 # A full lever throw is a deliberate drag from its projected pivot; the
 # actual 3D lever tips over in the rendered sequence, never a 2D button.
 if stage=="seal":b=a+Vector2(.045,-.12)
 return a.lerp(b,at)
func _dial_center(axis:int)->Vector2:
 var p=projection.dial_points[axis];return Vector2(p[0],p[1])
func _zoom()->Rect2:
 var stage=_current_stage()
 var c=(_dial_center(0)+_dial_center(1))*.5 if stage=="attune" else (_projected(stage,0.0)+_projected(stage,1.0))*.5
 var extent=Vector2(.46,.46)
 var at=(c-extent*.5).clamp(Vector2.ZERO,Vector2.ONE-extent)
 return Rect2(at,extent)
func _zoom_at(q:Vector2)->Vector2:
 var z=_zoom()
 return DETAIL.position+(q-z.position)/z.size*DETAIL.size
func _object_from_zoom(p:Vector2)->Vector2:
 var z=_zoom()
 return z.position+(p-DETAIL.position)/DETAIL.size*z.size
func _artifact_handle(axis:int,v:float)->Vector2:
 if tool=="attune":
  var center=_zoom_at(_dial_center(axis))
  return center+Vector2.from_angle(-PI/2+PI*v)*9.0
 return _zoom_at(_projected(tool,v))
func handle_point(axis:int=0)->Vector2:
 if tool not in MODEL_TOOLS:return super.handle_point(axis)+FALLBACK_OFFSET
 return _artifact_handle(axis,values.x if axis==0 else values.y)
func target_point(axis:int=0)->Vector2:
 if tool not in MODEL_TOOLS:return super.target_point(axis)+FALLBACK_OFFSET
 return _artifact_handle(axis,(target.x if axis==0 else target.y) if tool=="attune" else 1.0)
func _move(p:Vector2):
 if tool not in MODEL_TOOLS:super._move(p-FALLBACK_OFFSET);return
 if tool=="attune":
  var c=_zoom_at(_dial_center(drag_axis))
  var a=atan2(p.y-c.y,p.x-c.x)
  var value=clampf((a+PI/2)/PI,0,1)
  if drag_axis==0:values.x=value
  else:values.y=value
 else:
  var a=_artifact_handle(0,0.0);var b=_artifact_handle(0,1.0);var axis=b-a
  values.x=clampf((p-a).dot(axis)/maxf(axis.length_squared(),.01),0,1)
 queue_redraw()
func _gui_input(event):
 # Both the overview and the magnified actual physical component can operate
 # the same manipulator. Translating the pointer never commits a native turn.
 if tool in MODEL_TOOLS and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:main_drag=OVERVIEW.has_point(event.position)
 if main_drag and (event is InputEventMouseMotion or event is InputEventMouseButton):
  var e=event.duplicate()
  e.position=_zoom_at((event.position-OVERVIEW.position)/OVERVIEW.size)
  super._gui_input(e)
  if event is InputEventMouseButton and not event.pressed:main_drag=false
 else:super._gui_input(event)
func _draw():
 if projection.is_empty():super._draw();return
 _metal(Rect2(0,0,size.x,size.y),Color("#293337"))
 _apparatus(OVERVIEW)
 _label(Vector2(164,12),"EXAMINATION / "+_current_stage().to_upper(),BRASS,8)
 if tool.is_empty() or tool in MODEL_TOOLS:
  _metal(DETAIL.grow(2),Color("#536064"))
  _apparatus(DETAIL,_zoom())
  if tool!="attune":_label(Vector2(166,135),"DRAG / ARROWS + OK",STEEL,8)
  if tool=="attune":
   # Two aperture outlines are an independent optical reference, not a lamp
   # or a hidden gameplay answer. Adjust both real rendered dial positions.
   _metal(Rect2(173,125,121,15),Color("#192326"))
   draw_set_transform(Vector2(179,109),0,Vector2(.82,.45))
   _relation_trace(target.x,target.y,GREEN);_relation_trace(values.x,values.y,LIGHT)
   draw_set_transform(Vector2.ZERO)
  if not tool.is_empty():
   for axis in range(2 if tool=="attune" else 1):
    var p=handle_point(axis)
    draw_arc(p,6 if tool=="attune" else 8,0,TAU,32,GREEN if is_ready() else BRASS,1.6,true)
    if tool!="attune":
     var end=target_point(axis)
     draw_line(p,end,Color(BRASS,.66),1.2,true)
     draw_arc(end,6,0,TAU,32,GREEN if is_ready() else Color("#a2adab"),1.2,true)
  _label(Vector2(166,148),"CONTACT RECORDED" if committed else "ALIGNED / RELEASE" if is_ready() else "SELECT TOOL BELOW" if tool.is_empty() else "OPERATE HARDWARE",GREEN if is_ready() else LIGHT,8)
 else:
  draw_set_transform(FALLBACK_OFFSET)
  super._draw()
  draw_set_transform(Vector2.ZERO)
 for p in [Vector2(3,3),Vector2(size.x-3,3),Vector2(3,size.y-3),size-Vector2(3,3)]:_screw(p)
