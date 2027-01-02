extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Two actual authored basalt planes. These rotations are local drafts.
## The ordinary State.align_liminal_fold authority still decides the crossing.
signal verified(orientation:int,draft:Array)
signal exit_requested
signal draft_changed
const MODEL="res://assets/ritual-live/astral-fold-live.glb"
var draft:Array=[2,0]
var low_motion=false
var vp:SubViewport
var rig:Node3D
var cam:Camera3D
var parts:Array[Node3D]=[]
var base:Array[Transform3D]=[]
var face:TextureRect
var witness:Control
var caption:Label
var selected=0
var active=-1
var hovered=-1
var held_start=0
var grab_start=Vector2.ZERO
var grab_angle=0.0
var angular_grab=false
var keyboard=false
var committed=false
var ready_model=false
func configure(d:Array=[],low:bool=false):
 if d.size()==2:draft=[posmod(int(d[0]),4),posmod(int(d[1]),4)]
 low_motion=low
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Astral fold live alignment"
 accessibility_description="Rotate each actual stone slab until its gold directional inlay faces the other slab. Press the central verification lens. Arrows select a slab, Enter picks it up, arrows rotate, Enter releases."
 vp=SubViewport.new();vp.name="FoldViewport";vp.size=Vector2i(840,380);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var world=WorldEnvironment.new();var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#10151b");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#a1b4c2");env.ambient_light_energy=.52;world.environment=env;vp.add_child(world)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(MODEL)
 if rig==null:_fault("The folded instrument is unavailable.");return
 vp.add_child(rig);preload("res://scripts/LiveObjectMaterials.gd").apply(rig);PhysicalUI.place_stage(rig,vp)
 for n in ["FOLD_Left","FOLD_Right","FOLD_Confirm"]:
  var p=rig.find_child(n,true,false) as Node3D
  if p==null:_fault("A stone plane is missing.");return
  parts.append(p);base.append(p.transform)
 cam=Camera3D.new();vp.add_child(cam);cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=3.18;cam.position=Vector3(.35,7.9,4.4);cam.look_at(Vector3(0,.28,.22),Vector3.UP);cam.current=true
 for d in [[Vector3(-58,-34,0),.9,Color("#ffe7bc")],[Vector3(-32,140,0),.43,Color("#a4d0e1")],[Vector3(-18,45,0),.32,Color("#eccb99")]]:
  var light=DirectionalLight3D.new();vp.add_child(light);light.rotation_degrees=d[0];light.light_energy=d[1];light.light_color=d[2]
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 PhysicalUI.install_surface(face,self,vp)
 witness=Control.new();witness.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;caption.position=Vector2(8,5);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#ead6ae"));add_child(caption)
 ready_model=true
 _pose(0,draft[0]*PI/2);_pose(1,draft[1]*PI/2);_caption();call_deferred("grab_focus")
func _fault(t:String):
 caption=Label.new();caption.text=t;caption.position=Vector2(10,40);add_child(caption)
func _pose(p:int,angle:float):
 parts[p].transform=base[p];parts[p].rotate_y(angle)
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func screen_from_world(p:Vector3)->Vector2:return cam.unproject_position(p)/Vector2(vp.size)*size
func point_for(p:int)->Vector2:
 return screen_from_world(parts[p].global_position+Vector3(0,.39 if p<2 else .36,0))
func mark_point(p:int,quarter:int)->Vector2:
 var a=quarter*PI/2
 return screen_from_world(parts[p].global_position+Vector3(cos(a)*.65,.39,-sin(a)*.65))
func _nearest(p:Vector2)->int:
 var closest=-1;var best=INF
 for i in range(3):
  var dist=PhysicalUI.hit_score(parts[i],cam,vp,size,p,point_for(i))
  if dist<best:
   best=dist;closest=i
 return closest
func _draw_witness():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected if has_focus() else -1
 if p>=0:
  var b=PhysicalUI.hit_bounds(parts[p],cam,vp,size)
  witness.draw_rect(b,Color("#d6bd7945"),false,1.2)
  if p<2:
   # Indicate the witnessed inward edge without choosing or filing the answer.
   PhysicalUI.arrow(witness,point_for(p),mark_point(p,0 if p==0 else 2),Color("#d5c18d"))
   PhysicalUI.tag(witness,point_for(p)+Vector2(0,-62),"TURN GOLD EDGE INWARD",Color("#d5c18d"))
  else:PhysicalUI.tag(witness,point_for(2)+Vector2(0,23),"PRESS TO VERIFY",Color("#d5c18d"))
func _caption():
 if not is_instance_valid(caption):return
 var p=active if active>=0 else hovered if hovered>=0 else selected
 caption.text=["LEFT PLANE / drag the marked edge around its center","RIGHT PLANE / drag the marked edge around its center","INDEPENDENT LENS / press to test both marks"][p]
 if is_instance_valid(witness):witness.queue_redraw()
func _angle(p:int,pointer:Vector2)->float:
 var v=pointer/size*Vector2(vp.size);var origin=cam.project_ray_origin(v);var ray=cam.project_ray_normal(v)
 var c=parts[p].global_position;var hit=Plane(Vector3.UP,c.y+.39).intersects_ray(origin,ray)
 if hit==null:return draft[p]*PI/2
 var d:Vector3=hit-c
 if Vector2(d.x,d.z).length()<.12:return draft[p]*PI/2
 return atan2(-d.z,d.x)
func _begin(p:int,k:bool,grab:Vector2=Vector2.ZERO):
 if p<0 or committed:return
 active=p;selected=p;keyboard=k
 if p<2:
  held_start=draft[p];grab_start=grab
  angular_grab=not k and grab.distance_to(point_for(p))>9.0
  if angular_grab:grab_angle=_angle(p,grab)
 _caption()
func _move(pointer:Vector2):
 if active<0 or active>=2:return
 if pointer.distance_to(grab_start)<3.0:return
 var a=_angle(active,pointer)
 if angular_grab:a=held_start*PI/2+wrapf(a-grab_angle,-PI,PI)
 draft[active]=posmod(roundi(a/(PI/2)),4);_pose(active,a)
func _cancel():
 if active in [0,1]:
  draft[active]=held_start;_pose(active,held_start*PI/2)
 active=-1;keyboard=false;_caption()
func orientation()->int:
 if draft==[0,2]:return 1
 if draft==[2,0]:return 0
 return 2
func _finish(p:Vector2,k:bool):
 if active<0:return
 var i=active
 if i<2:
  _pose(i,draft[i]*PI/2);active=-1;keyboard=false;draft_changed.emit();_caption();return
 if not k and PhysicalUI.hit_score(parts[i],cam,vp,size,p,point_for(i))==INF:_cancel();return
 parts[2].translate(Vector3(0,-.035,0));vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 committed=true;active=-1;keyboard=false
 if low_motion:verified.emit(orientation(),draft.duplicate())
 else:
  var tw=create_tween();tw.tween_interval(.12);tw.tween_callback(func():verified.emit(orientation(),draft.duplicate()))
func _gui_input(e:InputEvent):
 if not ready_model or committed:return
 if e is InputEventMouseMotion:
  hovered=_nearest(e.position)
  if active>=0 and not keyboard:_move(e.position)
  _caption();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),false,e.position)
  elif active>=0:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false,e.position)
  else:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and active>=0:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if active<0:_begin(selected,true)
  else:_finish(point_for(active),true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var d=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selected=posmod(selected+d,3)
  elif keyboard and active<2:draft[active]=posmod(draft[active]+d,4);_pose(active,draft[active]*PI/2)
  _caption();accept_event()
