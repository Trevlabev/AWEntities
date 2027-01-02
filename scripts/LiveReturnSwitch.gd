extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Actual imported 3D apparatus. This presenter owns drafts only.
## Every accepted physical operation is still committed by DirectExposure/State.
signal operated(command:String)
signal exit_requested
const MODEL="res://assets/ritual-live/return-switch-live.glb"
const RECONSTRUCTION="res://assets/ritual-live/tactility-return-switch-live.glb"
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
var dial_before=0.0
var next_parts:Array[int]=[]
var local_hint=""
var tactility_model=false
var reflection_parts:Array[Node3D]=[]
var reflection_base:Array[Transform3D]=[]
func configure(d:Dictionary,low:bool=false):
 details=d.duplicate(true);low_motion=low
func _ready():
 mouse_filter=Control.MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Return Switch live examination"
 accessibility_description="Drag the physical ticket, retaining jaw or toggle, or rotate the two dials. Arrows select components; Enter manipulates one. Escape cancels a draft."
 vp=SubViewport.new();vp.name="Ritual3DViewport";vp.size=Vector2i(840,380);vp.own_world_3d=true
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.transparent_bg=false;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var world=WorldEnvironment.new()
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#10181c")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#9cb6c4");env.ambient_light_energy=.42
 world.environment=env;vp.add_child(world)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(RECONSTRUCTION)
 if rig!=null:
  tactility_model=true
  for n in NAMES+["RIT_TicketSlot","Reflection","Reflection_001","Reflection_002"]:
   if _tactility_child(n)==null:tactility_model=false;break
  if not tactility_model:rig.free();rig=null
 if rig==null:rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(MODEL)
 if rig==null:_fault("The instrument model could not be opened.");return
 vp.add_child(rig)
 if tactility_model:
  # Original packed enamel, oak and paper textures are the artistic upgrade.
  # Never let default autoplay mutate a native state-derived pose.
  for a in rig.find_children("*","AnimationPlayer",true,false):a.stop()
  for n in ["Reflection","Reflection_001","Reflection_002"]:
   var pane=_tactility_child(n)
   reflection_parts.append(pane);reflection_base.append(pane.transform)
 else:preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 PhysicalUI.place_stage(rig,vp)
 for n in NAMES:
  var part=rig.find_child(n,true,false) as Node3D
  if part==null:_fault("An instrument component is unavailable.");return
  parts.append(part);base.append(part.transform)
 slot=rig.find_child("RIT_TicketSlot",true,false) as Node3D
 if slot==null:_fault("The ticket reader is unavailable.");return
 cam=Camera3D.new();cam.name="RitualCamera";vp.add_child(cam)
 cam.projection=Camera3D.PROJECTION_ORTHOGONAL
 if tactility_model:
  cam.size=maxf(3.08,6.92/maxf(1.0,size.x/size.y));cam.position=Vector3(0,9.4,4.25);cam.look_at(Vector3(0,.28,0),Vector3.UP)
 else:
  cam.size=3.36;cam.position=Vector3(.85,7.7,3.15);cam.look_at(Vector3(0,.23,0),Vector3.UP)
 cam.current=true
 var key=DirectionalLight3D.new();key.name="ExaminationKey";vp.add_child(key);key.rotation_degrees=Vector3(-53,-38,0);key.light_energy=.85;key.light_color=Color("#fff0cc");key.shadow_enabled=preload("res://scripts/RitualPhysicalUI.gd").shadows()
 var fill=DirectionalLight3D.new();vp.add_child(fill);fill.rotation_degrees=Vector3(-30,135,0);fill.light_energy=.36;fill.light_color=Color("#a4cad1")
 var rim=DirectionalLight3D.new();vp.add_child(rim);rim.rotation_degrees=Vector3(-20,46,0);rim.light_energy=.27;rim.light_color=Color("#eac59a")
 face=TextureRect.new();face.name="LiveModelRender";face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 PhysicalUI.install_surface(face,self,vp)
 witness=Control.new();witness.name="PhysicalFocusWitness";witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 status=Label.new();status.name="ComponentDescription";status.mouse_filter=Control.MOUSE_FILTER_IGNORE
 status.position=Vector2(8,5);status.add_theme_font_size_override("font_size",10);status.add_theme_color_override("font_color",Color("#ead6ae"));status.add_theme_color_override("font_shadow_color",Color("#080e11"));status.add_theme_constant_override("shadow_offset_x",1);status.add_theme_constant_override("shadow_offset_y",1);add_child(status)
 ready_model=true
 restore_committed()
 _recommend()
 if not next_parts.is_empty():focus_part=next_parts[0]
 _update_caption()
 call_deferred("grab_focus")
func _tactility_child(n:String)->Node3D:
 if not is_instance_valid(rig):return null
 var found=rig.find_child(n,true,false) as Node3D
 if found==null:found=rig.find_child(n.replace("_00",".00"),true,false) as Node3D
 if found==null:found=rig.find_child(n.replace("_00","00"),true,false) as Node3D
 return found
func _fault(message:String):
 status=Label.new();status.text=message;status.add_theme_font_size_override("font_size",12);status.position=Vector2(12,60);add_child(status)
func _recommend():
 var f:Array=details.get("relations",[])
 if not f.has("inscribe"):next_parts=[0]
 elif not f.has("anchor"):next_parts=[1]
 elif not f.has("attune"):next_parts=[2,3]
 elif not f.has("seal"):next_parts=[4]
 else:next_parts=[]
func instruction()->String:
 if next_parts==[0]:return "Slide June’s 11:17 ticket into the reader; keep its destination visible."
 if next_parts==[1]:return "Slide the LAB catch to secure this room as your origin." if tactility_model else "Draw the retaining jaw closed to lock the lab as the origin."
 if next_parts==[2,3]:return "Turn both needles to their brass marks. Watch the glass come together."
 if next_parts==[4]:return "The platform is aligned. Throw RETURN; the test lamp must stay dark."
 return "Keep the independent lamp off."
func _update_caption():
 if not is_instance_valid(status):return
 var p=active if active>=0 else hovered if hovered>=0 else focus_part
 mouse_default_cursor_shape=Control.CURSOR_DRAG if active>=0 else Control.CURSOR_POINTING_HAND if hovered>=0 else Control.CURSOR_ARROW
 status.text=CAPTIONS[p] if p>=0 and p<CAPTIONS.size() else "Inspect the apparatus"
 if tactility_model and active in [2,3] and not details.get("relations",[]).has("inscribe"):status.text="Which platform? Read the ticket first."
 elif not local_hint.is_empty():status.text=local_hint
 elif tactility_model and p==1:status.text="LAB catch / slide right to its stop"
 elif active in [2,3]:
  if tactility_model:status.text+=" / ALIGNED" if absf(dial_values[active-2]-TARGETS[active-2])<=.08 else " / turn toward the brass notch"
  else:status.text+="  /  "+str(roundi(dial_values[active-2]*100.0))+"%"
 elif active in [0,1,4,7]:
  if tactility_model:status.text="At the physical stop — release" if drag_value>=.72 else CAPTIONS[active]
  else:status.text="RELEASE AT MARK  /  "+str(roundi(drag_value*100.0))+"%"
 if is_instance_valid(witness):witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var c=Color("#f3d59a")
 for j in next_parts:
  var at=point_for(j)
  if tactility_model and j==0:witness.draw_rect(PhysicalUI.hit_bounds(parts[j],cam,vp,size).grow(-3),c,false,1.3)
  else:witness.draw_arc(at,13,0,TAU,40,c,1.5,true)
  if j in [2,3]:
   var t=dial_target_point(j)
   var aligned=absf(dial_values[j-2]-TARGETS[j-2])<=.08
   witness.draw_arc(t,6,0,TAU,32,Color("#a5e0c1") if aligned else c,2,true)
   if not tactility_model:PhysicalUI.tag(witness,t+Vector2(0,8),"ALIGNED" if aligned else "MARK",Color("#a5e0c1") if aligned else c)
 var p=active if active>=0 else hovered if hovered>=0 else focus_part
 if p>=0:
  var at=point_for(p)
  if not (tactility_model and p==0):witness.draw_arc(at,10,0,TAU,32,Color("#f6e8c8"),1.3,true)
  if p in [0,1,4,7]:
   var target=end_pos if active>=0 else _target(p,at)
   PhysicalUI.arrow(witness,start_pos if active>=0 else at,target,Color("#a5e0c1"))
   if p==0 and not tactility_model:PhysicalUI.tag(witness,target+Vector2(0,9),"READER",Color("#a5e0c1"))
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
 var best=-1;var dist=INF
 for p in range(parts.size()):
  var d=PhysicalUI.hit_score(parts[p],cam,vp,size,pointer,point_for(p))
  if p in next_parts and d<INF:d*=.8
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
 if tactility_model:
  # The authored dial starts at twelve o'clock, rotates clockwise a full turn.
  return fposmod(atan2(d.x,-d.z)/TAU,1.0)
 var a=atan2(-d.z,d.x)
 return clampf((a+deg_to_rad(135.0))/deg_to_rad(270.0),0,1)
func dial_target_point(p:int)->Vector2:
 if tactility_model:
  var c=parts[p].global_position
  var a=TAU*TARGETS[p-2]
  return screen_from_world(c+Vector3(sin(a)*.376,-.021,-cos(a)*.376))
 var a=deg_to_rad(-135+270*TARGETS[p-2])
 var c=parts[p].global_position
 return screen_from_world(c+Vector3(cos(a)*.187,.075,-sin(a)*.187))
func _target(p:int,origin:Vector2)->Vector2:
 if tactility_model:
  if p==0:return screen_from_world(parts[0].global_position+Vector3(0,.06,-.59))
  if p==1:return screen_from_world(parts[1].global_position+Vector3(.52,.06,0))
  if p==4:return screen_from_world(parts[4].global_position+Vector3(0,.055,-.43))
  if p==7:return screen_from_world(parts[7].global_position+Vector3(.18,.06,0))
 if p==0:return screen_from_world(slot.global_position+Vector3(0,.06,0))
 if p==1:return origin+Vector2(32,0)
 if p==4:return origin+Vector2(0,-32)
 if p==7:return origin+Vector2(30,0)
 return origin
func drag_target(p:int)->Vector2:return _target(p,point_for(p))
func _pose(p:int,v:float):
 var part=parts[p];part.transform=base[p]
 match p:
  0:
   var source=part.global_position
   var to=source+Vector3(0,0,-.59) if tactility_model else slot.global_position+Vector3(0,.065,0)
   part.global_position=source.lerp(to,v)
  1:
   if tactility_model:part.translate(Vector3(.52*v,0,0))
   else:part.rotate_y(deg_to_rad(-65.0)*v)
  2,3:
   part.rotate_y(-TAU*v if tactility_model else deg_to_rad(270.0)*v)
   _update_reflections()
  4:part.rotate_x(1.46*v if tactility_model else .95*v)
  7:part.translate(Vector3(.22*v,0,0))
  _:part.translate(Vector3(0,-.045*v,0))
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func _update_reflections():
 if not tactility_model or reflection_parts.size()!=3:return
 # Display only, no gameplay facts are written. Each pane comes into relation
 # as its own control approaches the actual native normalized target.
 var left=clampf(1.0-absf(dial_values.x-TARGETS[0])*2.0,0.0,1.0)
 var right=clampf(1.0-absf(dial_values.y-TARGETS[1])*2.0,0.0,1.0)
 for i in range(3):reflection_parts[i].transform=reflection_base[i]
 reflection_parts[0].translate(Vector3(.115*left,0,0))
 reflection_parts[2].translate(Vector3(-.115*right,0,0))
 var platform=_tactility_child("PlatformInReflection")
 if platform!=null:
  # The image becomes whole only at the physical target; its subject is
  # the existing Dark Place platform, not an illuminated test lamp.
  var aligned=details.get("relations",[]).has("inscribe") and absf(dial_values.x-TARGETS[0])<.0001 and absf(dial_values.y-TARGETS[1])<.0001
  platform.visible=aligned
  for pane in reflection_parts:pane.visible=not aligned
func refresh_receipt(d:Dictionary):
 details=d.duplicate(true)
 committed=false;active=-1;hovered=-1;active_keyboard=false;drag_value=0.;dial_values=Vector2.ZERO;local_hint=""
 for j in range(parts.size()):parts[j].transform=base[j]
 restore_committed();_recommend()
 if not next_parts.is_empty():focus_part=next_parts[0]
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 _update_caption();grab_focus()
func restore_committed():
 var facts=details.get("relations",[])
 if facts.has("inscribe"):_pose(0,1)
 if facts.has("anchor"):_pose(1,1)
 if facts.has("attune"):
  dial_values=Vector2(TARGETS[0],TARGETS[1]);_pose(2,dial_values.x);_pose(3,dial_values.y)
 if facts.has("seal"):_pose(4,1)
 _update_reflections()
func _is_done(p:int)->bool:
 return ACTIONS[p] in details.get("relations",[])
func _begin(p:int,keyboard:bool=false,pointer:Vector2=Vector2.INF):
 if committed or not ready_model or p<0:return
 local_hint="";active=p;active_keyboard=keyboard;focus_part=p
 drag_value=dial_values[p-2] if p in [2,3] else 0.0
 var center=point_for(p)
 start_pos=center if keyboard or pointer==Vector2.INF else pointer
 end_pos=_target(p,center)
 if p!=0 and p<9:end_pos+=start_pos-center
 if p in [2,3]:dial_before=dial_values[p-2]
 _update_caption()
func _move(pointer:Vector2):
 if active<0:return
 if active in [2,3]:
  var val=_dial_pointer(active,pointer)
  if pointer.distance_to(dial_target_point(active))<12:val=TARGETS[active-2]
  dial_values[active-2]=val;_pose(active,val);_update_caption();return
 if active in [0,1,4,7]:
  var direction=end_pos-start_pos
  drag_value=clampf((pointer-start_pos).dot(direction)/maxf(direction.length_squared(),.01),0,1)
  if pointer.distance_to(end_pos)<10:drag_value=1.0
  _pose(active,drag_value);_update_caption()
func _cancel():
 if active<0:return
 var p=active;active=-1;active_keyboard=false
 if p in [2,3]:dial_values[p-2]=dial_before;_pose(p,dial_before)
 else:_pose(p,1 if _is_done(p) else 0)
 local_hint="Not at the stop yet. No exposure spent.";_update_caption()
func _commit(action:String):
 if committed:return
 committed=true;active=-1;active_keyboard=false;operated.emit(action)
func _finish(pointer:Vector2,keyboard:bool=false):
 if active<0:return
 var p=active
 if p in [2,3]:
  active=-1;active_keyboard=false
  if absf(dial_values.x-TARGETS[0])<=.08 and absf(dial_values.y-TARGETS[1])<=.08:_commit("attune")
  else:
   local_hint="One aligned. Match both witness marks." if absf(dial_values.x-TARGETS[0])<=.08 or absf(dial_values.y-TARGETS[1])<=.08 else "Turn until the needle meets the lit mark."
   _update_caption()
  return
 if p in [0,1,4,7]:
  if tactility_model and not keyboard and pointer.distance_to(start_pos)<5.0 and p in [1,4]:
   # click performs a direct operation only on these distinct physical switches
   # (ticket remains physical drag). No invisible UI answer buttons.
   drag_value=1.0
  if drag_value>=.72:
   _pose(p,1.0);_commit(ACTIONS[p])
  else:_cancel()
  return
 if not keyboard and pointer.distance_to(start_pos)>18:_cancel();return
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
   grab_focus();_begin(_nearest(event.position),false,event.position)
  else:
   if active>=0 and not active_keyboard:_move(event.position);_finish(event.position)
  accept_event();return
 if event is InputEventScreenTouch:
  if event.pressed:_begin(_nearest(event.position),false,event.position)
  else:
   if active>=0:_move(event.position);_finish(event.position)
  accept_event();return
 if event is InputEventScreenDrag and active>=0:_move(event.position);accept_event();return
 if event.is_action_pressed("ui_cancel") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_B):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if event.is_action_pressed("ui_accept") or (event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_A):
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
