extends Control
## Close inspection of an actual diegetic 3D environment and its moving parts.
## Local manipulations are drafts. Only native State/DirectExposure commits.
signal operated(command:String)
signal exit_requested
const ROOT="res://assets/ritual-live/"
const NAMES=["RIT_Observe","RIT_Ground","RIT_Shield","RIT_Anchor","RIT_Attune","RIT_Seal","RIT_Stabilize","RIT_Choice0","RIT_Choice1","RIT_Choice2"]
const COMMANDS=["observe","ground","shield","anchor","attune","seal","stabilize"]
var details:Dictionary={}
var kind=""
var choices:Array=[]
var parts:Array[Node3D]=[]
var base:Array[Transform3D]=[]
var enabled:Array[bool]=[]
var labels:Array[String]=[]
var slot:Node3D
var receiver_dial:Node3D
var receiver_dial_base:Transform3D
var ready_model=false
var locked=false
var low=false
var vp:SubViewport
var cam:Camera3D
var rig:Node3D
var witness:Control
var caption:Label
var selected=0
var hovered=-1
var active=-1
var via_keys=false
var value=0.0
var start=Vector2.ZERO
var destination=Vector2.ZERO
var dial=0.0
var old_dial=0.0
var read_once=false
func configure(d:Dictionary,motion:bool):
 details=d.duplicate(true);low=motion
 var site=str(d.site)
 kind="vacancy" if site=="thirteen:wild125" else "threshold" if site in ["astral_archive:wild101","astral_gallery:gallery-wild24"] else "call"
 if site=="office:wild62":choices=[["inscribe:voice","VOICE"],["inscribe:cadence","CADENCE"],["inscribe:room","ROOM"]]
 elif site=="astral_archive:wild101":choices=[["inscribe:archive","ARCHIVE"],["inscribe:directorate","DIRECTORATE"],["inscribe:platform","PLATFORM 3"]]
 elif site=="astral_gallery:gallery-wild24":choices=[["inscribe:appearance","APPEARANCE"],["inscribe:destination","DESTINATION"],["inscribe:origin","ORIGIN"]]
 elif site=="thirteen:wild125":choices=[["inscribe:person","PERSON"],["inscribe:chair","CHAIR"],["inscribe:vacancy","VACANCY"]]
 labels=["Lift the receiver to listen","Press the earth contact","Close the physical guard","Secure the receiver’s local cradle","Turn the dial to its fixed witness mark","Close the return latch","Press reset to recover focus"]
 if kind=="threshold":labels[0]="Turn the aperture; inspect the unchanged floor mark";labels[3]="Slide the origin stop into place";labels[4]="Align the aperture with the survey mark";labels[5]="Close the aperture’s retaining latch"
 if kind=="vacancy":labels[0]="Move the chair to inspect what stays vacant";labels[2]="Swing the screen across the pressure";labels[3]="Hold the open boundary with its floor stop";labels[4]="Align the invitation dial, leaving the space unoccupied";labels[5]="Accept the approach without filling the place"
 for c in choices:labels.append("Carry the "+str(c[1]).to_lower()+" witness into the record holder")
func _fault(msg:String):
 var l=Label.new();l.text=msg;l.position=Vector2(10,30);add_child(l)
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=FOCUS_ALL
 accessibility_name="Live "+kind+" examination"
 accessibility_description="Manipulate the actual components. Arrows select; Enter begins operation, arrows move or rotate; Enter confirms. Escape cancels a draft or exits."
 vp=SubViewport.new();vp.name="EntityObjectViewport";vp.size=Vector2i(880,420);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#131c22");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#9cafbf");env.ambient_light_energy=.42
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var file="living-"+kind+"-live.glb"
 if details.site=="astral_gallery:gallery-wild24":file="living-portallax-live.glb"
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(ROOT+file)
 if rig==null:_fault("Artifact unavailable. Step back and retry.");return
 vp.add_child(rig)
 preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 cam=Camera3D.new();cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=2.55;vp.add_child(cam)
 cam.position=Vector3(.7,7.5,4.25) if kind=="call" else Vector3(1.2,5.3,6.65)
 cam.look_at(Vector3(0,.38 if kind=="call" else .61,0),Vector3.UP);cam.current=true
 for i in range(3):
  var l=DirectionalLight3D.new();l.rotation_degrees=[Vector3(-52,-34,0),Vector3(-32,135,0),Vector3(-18,44,0)][i];l.light_color=[Color("#ffe3b1"),Color("#a4c6dd"),Color("#e1c8a5")][i];l.light_energy=[.84,.39,.28][i];l.shadow_enabled=i==0;vp.add_child(l)
 for i in range(NAMES.size()):
  var part=rig.find_child(NAMES[i],true,false) as Node3D
  if part==null:_fault("A model component is missing.");return
  parts.append(part);base.append(part.transform)
  enabled.append(i<7 or i-7<choices.size())
  if i>=7 and choices.is_empty():part.hide()
 var record_slot=rig.find_child("RIT_RecordSlot",true,false) as Node3D
 if record_slot==null:_fault("Record holder unavailable.");return
 slot=record_slot
 if kind=="call":
  receiver_dial=rig.find_child("RIT_Dial",true,false) as Node3D
  if receiver_dial!=null:receiver_dial_base=receiver_dial.transform
 if choices.is_empty():slot.hide()
 var view=TextureRect.new();view.name="LiveEntityRender";view.texture=vp.get_texture();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_SCALE;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(view);view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(witness);witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.name="PhysicalComponentCaption";caption.position=Vector2(7,3);caption.add_theme_font_size_override("font_size",9);caption.add_theme_color_override("font_color",Color("#ead5a9"));caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(caption)
 ready_model=true
 _restore()
 if not details.get("evidence",false) and not choices.is_empty():selected=0
 _caption();call_deferred("grab_focus")
func _restore():
 var facts:Array=details.get("relations",[])
 if details.get("evidence",false) and (kind!="call" or not facts.has("anchor")):_pose(0,1)
 for i in range(1,7):
  if COMMANDS[i] in facts:_pose(i,1.0)
 if facts.has("attune"):dial=1.0
 if facts.has("inscribe"):
  var correct=2 if kind=="vacancy" or details.site=="astral_gallery:gallery-wild24" else 0 if kind=="threshold" else 1
  if not choices.is_empty():_pose(7+correct,1)
 # For older legacy receipts, step information remains owned by the native system.
func point_world(p:Vector3)->Vector2:return cam.unproject_position(p)/Vector2(vp.size)*size
func point_for(i:int)->Vector2:
 return point_world(parts[i].global_position+Vector3(0,.065,0))
func _nearest(p:Vector2)->int:
 var best=-1;var dist=24.0
 for i in range(parts.size()):
  if not enabled[i]:continue
  var d=p.distance_to(point_for(i))
  if d<dist:best=i;dist=d
 return best
func _caption():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected
 caption.text=labels[p]
 witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected if has_focus() else -1
 if p>=0:
  witness.draw_arc(point_for(p),10,0,TAU,40,Color("#e0c493"),1.1,true)
  if active>=7:
   witness.draw_arc(point_world(slot.global_position),13,0,TAU,40,Color("#a6c6b5"),1.3,true)
func _pose(i:int,v:float):
 var p=parts[i];p.transform=base[i]
 match i:
  0:
   if kind=="call":p.translate(Vector3(.27*v,.37*v,-.13*v));p.rotate_z(-.24*v)
   elif kind=="threshold":p.rotate_y(PI*.8*v)
   else:p.translate(Vector3(.60*v,0,-.18*v));p.rotate_y(-.22*v)
  1,6:p.translate(Vector3(0,-.045*v,0))
  2:
   if kind=="vacancy":p.rotate_y(PI*.46*v);p.translate(Vector3(.19*v,0,0))
   else:p.translate(Vector3(.38*v,0,0))
  3:p.translate(Vector3(.38*v,0,0))
  4:
   p.rotate_y(-PI*v)
   if kind=="call" and receiver_dial!=null:
    receiver_dial.transform=receiver_dial_base;receiver_dial.rotate_y(-PI*v)
   elif kind=="threshold":
    parts[0].transform=base[0];parts[0].rotate_y(PI*.8*(1.0-v))
   elif kind=="vacancy" and details.get("evidence",false):
    parts[0].transform=base[0];parts[0].translate(Vector3(.60,0,-.18));parts[0].rotate_y(-.22-.24*v)
  5:p.translate(Vector3(.36*v,0,0))
  _:
   var at=p.global_position
   p.global_position=at.lerp(slot.global_position+Vector3(0,.085,0),v)
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
func drag_target(i:int)->Vector2:
 if i>=7:return point_world(slot.global_position+Vector3(0,.085,0))
 if i==0:return start+Vector2(30,-27) if kind=="call" else start+Vector2(42,-10) if kind=="threshold" else start+Vector2(44,0)
 if i in [2,3,5]:return start+Vector2(27,0)
 return start
func dial_target()->Vector2:
 var p=parts[4].global_position
 return point_world(p+Vector3(-.31,.08,0))
func _dial_value(pointer:Vector2)->float:
 var a=pointer/size*Vector2(vp.size);var c=parts[4].global_position
 var hit=Plane(Vector3.UP,c.y+.08).intersects_ray(cam.project_ray_origin(a),cam.project_ray_normal(a))
 if hit==null:return dial
 var diff:Vector3=hit-c
 if Vector2(diff.x,diff.z).length()<.025:return dial
 return clampf(absf(atan2(diff.z,diff.x))/PI,0,1)
func _move(pointer:Vector2):
 if active<0:return
 if active==4:
  value=_dial_value(pointer);dial=value;_pose(active,value);return
 if active in [1,6]:return
 var axis=destination-start
 value=clampf((pointer-start).dot(axis)/maxf(.01,axis.length_squared()),0,1)
 _pose(active,value)
func _begin(i:int,k:bool):
 if i<0 or not enabled[i] or locked:return
 active=i;selected=i;via_keys=k;old_dial=dial;value=dial if i==4 else 0
 start=point_for(i);destination=drag_target(i);_caption()
func _cancel():
 if active<0:return
 var i=active
 if i==4:dial=old_dial;_pose(i,dial)
 elif i==0:_pose(i,1.0 if details.get("evidence",false) and (kind!="call" or not details.get("relations",[]).has("anchor")) else 0.0)
 elif i<7:_pose(i,1.0 if COMMANDS[i] in details.get("relations",[]) else 0.0)
 else:_pose(i,0)
 active=-1;via_keys=false;_caption()
func _emit(action:String):
 if locked:return
 locked=true;active=-1;via_keys=false;operated.emit(action)
func _finish(p:Vector2,keys:bool):
 if active<0:return
 var i=active
 if i in [1,6]:
  if keys or p.distance_to(point_for(i))<20:
   _pose(i,1.0)
   if low:_emit(COMMANDS[i])
   else:
    var t=create_tween();t.tween_interval(.12);t.tween_callback(func():_emit(COMMANDS[i]))
   return
 elif i==4:
  if value>.92:
   _pose(i,1);_emit("attune");return
  active=-1;via_keys=false;_caption();return
 elif value>.85:
  _pose(i,1)
  if i>=7:
   var action=str(choices[i-7][0])
   if details.get("mode","") not in ["relation:v3","relation:v4"]:action="inscribe"
   _emit(action)
  else:
   # Legacy sequence saves cannot observe, preserve their native rules.
   if i==0 and not str(details.get("mode","")).begins_with("relation:"):
    _pose(0,0);active=-1;via_keys=false;return
   _emit(COMMANDS[i])
  return
 _cancel()
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  hovered=_nearest(e.position)
  if active>=0 and not via_keys:_move(e.position)
  _caption();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),false)
  elif active>=0:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false)
  elif active>=0:_move(e.position);_finish(e.position,false)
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
  var step=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:
   selected=posmod(selected+step,parts.size())
   while not enabled[selected]:selected=posmod(selected+step,parts.size())
  elif via_keys:
   value=clampf(value+step*.25,0.0,1.0)
   if active==4:dial=value
   _pose(active,value)
  _caption();accept_event()
