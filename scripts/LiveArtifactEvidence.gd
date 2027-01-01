extends Control
## Physical object close-ups for the existing native phone, clock, key puzzles.
## All drafts are transient; Main passes only the actual instrument reading to State.
signal submitted(draft:Array)
signal key_placed
signal exit_requested
const PATH="res://assets/ritual-live/"
const BOUNDARIES=["lobby","staff","corridor"]
var kind=""
var phase=0
var draft:Array=[]
var details:Dictionary={}
var vp:SubViewport
var rig:Node3D
var cam:Camera3D
var parts:Array[Node3D]=[]
var base:Array[Transform3D]=[]
var labels:Array[String]=[]
var active=-1
var hovered=-1
var selected=0
var keyboard=false
var pressed_at=Vector2.ZERO
var pressed_value=0
var ready_model=false
var locked=false
var low=false
var caption:Label
var witness:Control
var key_position:Vector3
var key_dish:Node3D
var boundaries:Array[Node3D]=[]
var anchor_names:Array[String]=[]
func configure(id:String,stage:int,values:Array,d:Dictionary,low_motion:bool=false):
 kind=id;phase=stage;draft=values.duplicate();details=d.duplicate(true);low=low_motion
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=FOCUS_ALL;accessibility_name="Live physical "+kind+" investigation"
 accessibility_description="Controls are parts of the actual object. Arrows navigate; Enter begins or confirms a manipulation. Escape cancels or leaves."
 vp=SubViewport.new();vp.name="Artifact3DViewport";vp.size=Vector2i(880,400);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;add_child(vp)
 var world=WorldEnvironment.new();var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#121a1e")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#afbec5");env.ambient_light_energy=.42;world.environment=env;vp.add_child(world)
 var path=PATH+{"phone":"unlisted-extension-live.glb","clock":"chronal-index-live.glb","key":"key-xiii-live.glb"}[kind]
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(path)
 if rig==null:return
 vp.add_child(rig)
 preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 cam=Camera3D.new();cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=3.2;vp.add_child(cam)
 cam.position=Vector3(.85,7.6,3.2) if kind=="phone" else Vector3(1.15,5.8,5.2)
 cam.look_at(Vector3(0,.22 if kind=="phone" else .62,0),Vector3.UP);cam.current=true
 for i in range(3):
  var light=DirectionalLight3D.new();vp.add_child(light)
  light.rotation_degrees=[Vector3(-55,-35,0),Vector3(-32,135,0),Vector3(-20,46,0)][i]
  light.light_energy=[.82,.36,.26][i];light.light_color=[Color("#fff0cf"),Color("#9dc3cd"),Color("#eac59a")][i];light.shadow_enabled=i==0
 match kind:
  "phone":
   anchor_names=["RIT_Gap1","RIT_Gap2","RIT_Gap3","RIT_Test"]
   labels=["First silence interval","Second silence interval","Third silence interval","Comparison lever / attest reading"]
  "clock":
   anchor_names=["RIT_CardA","RIT_CardB","RIT_Interval","RIT_Test"]
   labels=["Original card A / slide","Original card B / slide","Measure surviving interval","Punch lever / attest readings"]
  "key":
   key_dish=rig.find_child("RIT_Dish",true,false) as Node3D
   for j in range(3):boundaries.append(rig.find_child("RIT_Boundary"+str(j),true,false) as Node3D)
   if phase==2:
    anchor_names=["RIT_Endpoint1","RIT_Endpoint2","RIT_Key"]
    labels=["Departure witness / place token","Arrival witness / place token","Key XIII / attest"]
   else:
    anchor_names=["RIT_Key"];labels=["Key XIII / carry to Mara’s dish"]
 for n in anchor_names:
  var part=rig.find_child(n,true,false) as Node3D
  if part==null:return
  parts.append(part);base.append(part.transform)
 var render=TextureRect.new();render.name="ArtifactLiveModel";render.texture=vp.get_texture();render.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;render.stretch_mode=TextureRect.STRETCH_SCALE;render.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(render);render.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(witness);witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.position=Vector2(10,5);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#e8ce9a"));add_child(caption)
 ready_model=true
 if kind=="key" and phase in [1,2] and key_dish!=null:
  # The key remains in Mara’s dish after the independent staff-latch
  # reading. Its physical resting state must agree with the native case.
  var k=0 if phase==1 else 2
  parts[k].global_position=key_dish.global_position+Vector3(0,.07,0)
  parts[k].rotate_x(-PI/2)
  base[k]=parts[k].transform
 for i in range(draft.size()):_pose_value(i)
 _caption();call_deferred("grab_focus")
func point_world(p:Vector3)->Vector2:return cam.unproject_position(p)/Vector2(vp.size)*size
func point_for(i:int)->Vector2:return point_world(parts[i].global_position+Vector3(0,.045,0))
func _nearest(pos:Vector2)->int:
 var index=-1;var best=26.0
 for i in range(parts.size()):
  var distance=point_for(i).distance_to(pos)
  if distance<best:index=i;best=distance
 return index
func _caption():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected
 var line=labels[p]
 if p<draft.size():
  line+=" / "+str(draft[p]).to_upper()
 caption.text=line;witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected if has_focus() else -1
 if p>=0:witness.draw_arc(point_for(p),12,0,TAU,40,Color("#edce91"),1.2,true)
func _is_submit(i:int)->bool:return (kind in ["clock","phone"] and i==3) or (kind=="key" and phase==2 and i==2)
func _limits(i:int)->Vector2i:
 if kind=="phone":return Vector2i(1,3)
 if kind=="clock":return Vector2i(-8,8) if i<2 else Vector2i(1,6)
 return Vector2i(0,2)
func _num(i:int)->int:return maxi(0,BOUNDARIES.find(draft[i])) if kind=="key" else int(draft[i])
func _set_value(i:int,value:int):
 var limits=_limits(i);var v=clampi(value,limits.x,limits.y)
 draft[i]=BOUNDARIES[v] if kind=="key" else v;_pose_value(i);_caption()
func _pose_value(i:int):
 if i>=parts.size():return
 var p=parts[i];p.transform=base[i];var v=_num(i)
 if kind=="phone":p.translate(Vector3((v-1)*.34,0,0))
 elif kind=="clock":p.translate(Vector3(v*.0625 if i<2 else (v-1)*.175,0,0))
 elif kind=="key" and phase==2:p.global_position=boundaries[v].global_position+Vector3(0,.045,.04 if i==0 else -.04)
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func _projection_value(i:int,pos:Vector2)->int:
 if kind=="key":
  var best=9999.;var found=0
  for j in range(3):
   var dist=point_world(boundaries[j].global_position).distance_to(pos)
   if dist<best:best=dist;found=j
  return found
 var limits=_limits(i);var orig=parts[i].global_position
 var span=.34 if kind=="phone" else .0625 if i<2 else .175
 var left=orig+Vector3((limits.x-_num(i))*span,0,0)
 var right=orig+Vector3((limits.y-_num(i))*span,0,0)
 var a=point_world(left);var b=point_world(right);var v=clampf((pos-a).dot(b-a)/maxf((b-a).length_squared(),.01),0,1)
 return roundi(lerpf(limits.x,limits.y,v))
func _begin(i:int,via_keys:bool=false):
 if i<0 or locked or (kind=="key" and phase==1):return
 active=i;selected=i;keyboard=via_keys;pressed_at=point_for(i)
 if i<draft.size():pressed_value=_num(i)
 if kind=="key" and phase==0:key_position=parts[0].global_position
 _caption()
func _move(p:Vector2):
 if active<0:return
 if kind=="key" and phase==0:
  var a=pressed_at;var b=point_world(key_dish.global_position+Vector3(0,.065,0));var axis=b-a
  var val=clampf((p-a).dot(axis)/maxf(axis.length_squared(),.01),0,1)
  parts[0].basis=base[0].basis.rotated(Vector3.RIGHT,-PI*.5*val)
  parts[0].global_position=key_position.lerp(key_dish.global_position+Vector3(0,.07,0),val)
  vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 elif active<draft.size():_set_value(active,_projection_value(active,p))
func _cancel():
 if active<0:return
 if kind=="key" and phase==0:parts[0].basis=base[0].basis;parts[0].global_position=key_position;vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 elif active<draft.size():_set_value(active,pressed_value)
 active=-1;keyboard=false;_caption()
func _finish(p:Vector2,via_keys:bool=false):
 if active<0:return
 var i=active
 if kind=="key" and phase==0:
  if parts[0].global_position.distance_to(key_dish.global_position+Vector3(0,.07,0))<.10:
   locked=true;key_placed.emit();return
  _cancel();return
 if _is_submit(i):
  if via_keys or p.distance_to(point_for(i))<24:
   locked=true
   var part=parts[i]
   var initial=part.transform
   var commit=func():submitted.emit(draft.duplicate())
   if low:
    commit.call()
   else:
    # Actual punch/compare latch or key moves before the native attestation.
    var t=create_tween();t.tween_method(func(v:float):
     if not is_instance_valid(part):return
     part.transform=initial
     if kind=="key":part.rotate_y(-.6*v)
     else:part.translate(Vector3(0,-.05*v,0));part.rotate_x(.30*v)
     vp.render_target_update_mode=SubViewport.UPDATE_ONCE
     ,0.0,1.0,.13)
    t.tween_callback(commit)
   return
  _cancel();return
 active=-1;keyboard=false;_caption()
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  hovered=_nearest(e.position)
  if active>=0 and not keyboard:_move(e.position)
  _caption();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position))
  elif active>=0:_move(e.position);_finish(e.position)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position))
  elif active>=0:_move(e.position);_finish(e.position)
  accept_event();return
 if e is InputEventScreenDrag and active>=0:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active<0:_begin(selected,true)
  else:_finish(point_for(active),true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var direction=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selected=posmod(selected+direction,parts.size())
  elif keyboard:
   if kind=="key" and phase==0:_move(point_world(key_dish.global_position) if direction>0 else pressed_at)
   elif active<draft.size():_set_value(active,_num(active)+direction)
  _caption();accept_event()
