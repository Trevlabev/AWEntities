extends Control
## Actual imported 3D apparatus. This presenter owns drafts only.
## Every accepted physical operation is still committed by DirectExposure/State.
signal operated(command:String)
signal exit_requested
const MODEL="res://assets/ritual-live/return-switch-live.glb"
const NAMES=["RIT_Ticket","RIT_Anchor","RIT_DialA","RIT_DialB","RIT_Seal","RIT_Observe","RIT_Ground","RIT_Shield","RIT_Stabilize"]
const ACTIONS=["inscribe","anchor","attune","attune","seal","observe","ground","shield","stabilize"]
const CAPTIONS=["June’s ticket / slide into reader","Retaining jaw / draw inward","Phase dial / align its witness mark","Return dial / align its witness mark","Return toggle / throw lever","Optical reading / press lens collar","Ground contact / press earth","Guard slide / engage","Reset / restore focus"]
const TARGETS=[.75,.375]
var details:Dictionary={}
var low_motion=false
var vp:SubViewport
var rig:Node3D
var cam:Camera3D
var parts:Array[Node3D]=[]
var base:Array[Transform3D]=[]
var slot:Node3D
var face:TextureRect
var focus_part=0
var hovered=-1
var active=-1
var active_keyboard=false
var drag_value=0.0
var dial_values=Vector2.ZERO
var committed=false
var ready_model=false
var status:Label
var witness:Control
var start_pos=Vector2.ZERO
var end_pos=Vector2.ZERO
func configure(d:Dictionary,low:bool=false):
 details=d.duplicate(true);low_motion=low
func _ready():
 mouse_filter=Control.MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Return Switch live examination"
 accessibility_description="Drag the physical ticket, retaining jaw or toggle, or rotate the two dials. Arrows select components; Enter manipulates one. Escape cancels a draft."
 vp=SubViewport.new();vp.name="Ritual3DViewport";vp.size=Vector2i(840,380);vp.own_world_3d=true
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.transparent_bg=false;vp.msaa_3d=Viewport.MSAA_2X;add_child(vp)
 var world=WorldEnvironment.new()
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#10181c")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#9cb6c4");env.ambient_light_energy=.42
 world.environment=env;vp.add_child(world)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(MODEL)
 if rig==null:_fault("The instrument model could not be opened.");return
 vp.add_child(rig)
 preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 for n in NAMES:
  var part=rig.find_child(n,true,false) as Node3D
  if part==null:_fault("An instrument component is unavailable.");return
  parts.append(part);base.append(part.transform)
 slot=rig.find_child("RIT_TicketSlot",true,false) as Node3D
 if slot==null:_fault("The ticket reader is unavailable.");return
 cam=Camera3D.new();cam.name="RitualCamera";vp.add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=3.06;cam.position=Vector3(.85,7.7,3.15);cam.look_at(Vector3(0,.23,0),Vector3.UP);cam.current=true
 var key=DirectionalLight3D.new();key.name="ExaminationKey";vp.add_child(key);key.rotation_degrees=Vector3(-53,-38,0);key.light_energy=.85;key.light_color=Color("#fff0cc");key.shadow_enabled=true
 var fill=DirectionalLight3D.new();vp.add_child(fill);fill.rotation_degrees=Vector3(-30,135,0);fill.light_energy=.36;fill.light_color=Color("#a4cad1")
 var rim=DirectionalLight3D.new();vp.add_child(rim);rim.rotation_degrees=Vector3(-20,46,0);rim.light_energy=.27;rim.light_color=Color("#eac59a")
 face=TextureRect.new();face.name="LiveModelRender";face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 witness=Control.new();witness.name="PhysicalFocusWitness";witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 status=Label.new();status.name="ComponentDescription";status.mouse_filter=Control.MOUSE_FILTER_IGNORE
 status.position=Vector2(8,5);status.add_theme_font_size_override("font_size",10);status.add_theme_color_override("font_color",Color("#ead6ae"));status.add_theme_color_override("font_shadow_color",Color("#080e11"));status.add_theme_constant_override("shadow_offset_x",1);status.add_theme_constant_override("shadow_offset_y",1);add_child(status)
 ready_model=true
 restore_committed()
 _update_caption()
 call_deferred("grab_focus")
func _fault(message:String):
 status=Label.new();status.text=message;status.add_theme_font_size_override("font_size",12);status.position=Vector2(12,60);add_child(status)
func _update_caption():
 if not is_instance_valid(status):return
 var p=active if active>=0 else hovered if hovered>=0 else focus_part
 status.text=CAPTIONS[p] if p>=0 and p<CAPTIONS.size() else "Inspect the apparatus"
 if active in [2,3]:status.text+="  /  "+str(roundi(dial_values[active-2]*100.0))+"%"
 if is_instance_valid(witness):witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 # Subtle focus witness, exactly over the actual selected physical element.
 # No remote tool grid and no answer arrows.
 var p=active if active>=0 else hovered if hovered>=0 else focus_part if has_focus() else -1
 if p>=0:
  var at=point_for(p)
  witness.draw_arc(at,11 if p in [2,3] else 12,-PI*.95,PI*.95,40,Color("#ddc28b"),1.15,true)
func screen_from_world(pos:Vector3)->Vector2:
 if not ready_model:return Vector2.ZERO
 return cam.unproject_position(pos)/Vector2(vp.size)*size
func world_for(p:int)->Vector3:
 var offset=Vector3(0,.06,0)
 if p==4:offset=Vector3(0,.055,.035)
 if p in [2,3]:offset=Vector3(0,.10,0)
 return parts[p].global_position+offset
func point_for(p:int)->Vector2:
 return screen_from_world(world_for(p))
func _nearest(pointer:Vector2)->int:
 var best=-1;var dist=23.0
 for p in range(parts.size()):
  var d=pointer.distance_to(point_for(p))
  if d<dist:dist=d;best=p
 return best
func _to_viewport(pos:Vector2)->Vector2:
 return pos/size*Vector2(vp.size)
func _dial_pointer(p:int,pointer:Vector2)->float:
 var v=_to_viewport(pointer);var origin=cam.project_ray_origin(v);var ray=cam.project_ray_normal(v)
 var c=parts[p].global_position
 var plane=Plane(Vector3.UP,c.y+.08)
 var hit=plane.intersects_ray(origin,ray)
 if hit==null:return dial_values[p-2]
 var d:Vector3=hit-c
 if Vector2(d.x,d.z).length()<.035:return dial_values[p-2]
 var a=atan2(-d.z,d.x)
 return clampf((a+deg_to_rad(135.0))/deg_to_rad(270.0),0,1)
func dial_target_point(p:int)->Vector2:
 var a=deg_to_rad(-135+270*TARGETS[p-2])
 var c=parts[p].global_position
 return screen_from_world(c+Vector3(cos(a)*.187,.075,-sin(a)*.187))
func drag_target(p:int)->Vector2:
 if p==0:return screen_from_world(slot.global_position+Vector3(0,.06,0))
 if p==1:return start_pos+Vector2(23,0)
 if p==4:return start_pos+Vector2(0,-28)
 if p==7:return start_pos+Vector2(22,0)
 return start_pos
func _pose(p:int,v:float):
 var part=parts[p];part.transform=base[p]
 match p:
  0:
   var source=part.global_position
   var to=slot.global_position+Vector3(0,.065,0)
   part.global_position=source.lerp(to,v)
  1:part.rotate_y(deg_to_rad(-65.0)*v)
  2,3:part.rotate_y(deg_to_rad(270.0)*v)
  4:part.rotate_x(.95*v)
  7:part.translate(Vector3(.22*v,0,0))
  _:part.translate(Vector3(0,-.045*v,0))
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func restore_committed():
 var facts=details.get("relations",[])
 if facts.has("inscribe"):_pose(0,1)
 if facts.has("anchor"):_pose(1,1)
 if facts.has("attune"):
  dial_values=Vector2(TARGETS[0],TARGETS[1]);_pose(2,dial_values.x);_pose(3,dial_values.y)
 if facts.has("seal"):_pose(4,1)
func _is_done(p:int)->bool:
 return ACTIONS[p] in details.get("relations",[])
func _begin(p:int,keyboard:bool=false):
 if committed or not ready_model or p<0:return
 active=p;active_keyboard=keyboard;focus_part=p
 drag_value=dial_values[p-2] if p in [2,3] else 0.0
 start_pos=point_for(p);end_pos=drag_target(p)
 _update_caption()
func _move(pointer:Vector2):
 if active<0:return
 if active in [2,3]:
  var val=_dial_pointer(active,pointer);dial_values[active-2]=val;_pose(active,val);_update_caption();return
 if active in [0,1,4,7]:
  var direction=end_pos-start_pos
  drag_value=clampf((pointer-start_pos).dot(direction)/maxf(direction.length_squared(),.01),0,1)
  _pose(active,drag_value)
func _cancel():
 if active<0:return
 var p=active;active=-1;active_keyboard=false
 if p not in [2,3]:_pose(p,1 if _is_done(p) else 0)
 _update_caption()
func _commit(action:String):
 if committed:return
 committed=true;active=-1;active_keyboard=false;operated.emit(action)
func _finish(pointer:Vector2,keyboard:bool=false):
 if active<0:return
 var p=active
 if p in [2,3]:
  active=-1;active_keyboard=false
  if absf(dial_values.x-TARGETS[0])<=.08 and absf(dial_values.y-TARGETS[1])<=.08:_commit("attune")
  else:_update_caption()
  return
 if p in [0,1,4,7]:
  if drag_value>=.85:
   _pose(p,1.0);_commit(ACTIONS[p])
  else:_cancel()
  return
 if not keyboard and pointer.distance_to(point_for(p))>24:_cancel();return
 _pose(p,1)
 if low_motion:_commit(ACTIONS[p])
 else:
  var tw=create_tween();tw.tween_interval(.12);tw.tween_callback(func():_commit(ACTIONS[p]))
func _gui_input(event:InputEvent):
 if not ready_model or committed:return
 if event is InputEventMouseMotion:
  hovered=_nearest(event.position)
  if active>=0 and not active_keyboard:_move(event.position)
  _update_caption();accept_event();return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  if event.pressed:
   grab_focus();_begin(_nearest(event.position))
  else:
   if active>=0 and not active_keyboard:_move(event.position);_finish(event.position)
  accept_event();return
 if event is InputEventScreenTouch:
  if event.pressed:_begin(_nearest(event.position))
  else:
   if active>=0:_move(event.position);_finish(event.position)
  accept_event();return
 if event is InputEventScreenDrag and active>=0:_move(event.position);accept_event();return
 if event.is_action_pressed("ui_cancel"):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if event.is_action_pressed("ui_accept"):
  if active<0:_begin(focus_part,true)
  else:_finish(point_for(active),true)
  accept_event();return
 if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down"):
  var direction=1 if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_up") else -1
  if active<0:focus_part=posmod(focus_part+direction,parts.size())
  elif active_keyboard:
   if active in [2,3]:
    dial_values[active-2]=clampf(dial_values[active-2]+direction*.125,0,1);_pose(active,dial_values[active-2])
   elif active in [0,1,4,7]:
    drag_value=clampf(drag_value+direction*.25,0,1);_pose(active,drag_value)
  _update_caption();accept_event()
