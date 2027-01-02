extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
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
var initial_center=Vector2.ZERO
var local_hint=""
var suggested:Array[int]=[]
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
 for c in choices:labels.append("Drag "+str(c[1])+" to the record holder")
 _suggest()
func _fault(msg:String):
 var l=Label.new();l.text=msg;l.position=Vector2(10,30);add_child(l)
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=FOCUS_ALL
 accessibility_name="Live "+kind+" examination"
 accessibility_description="Manipulate the actual components. Arrows select; Enter begins operation, arrows move or rotate; Enter confirms. Escape cancels a draft or exits."
 vp=SubViewport.new();vp.name="EntityObjectViewport";vp.size=Vector2i(880,420);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#131c22");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#9cafbf");env.ambient_light_energy=.42
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var file="living-"+kind+"-live.glb"
 if details.site=="astral_gallery:gallery-wild24":file="living-portallax-live.glb"
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(ROOT+file)
 if rig==null:_fault("Artifact unavailable. Step back and retry.");return
 vp.add_child(rig)
 preload("res://scripts/LiveObjectMaterials.gd").apply(rig);PhysicalUI.place_stage(rig,vp)
 cam=Camera3D.new();cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=2.92;vp.add_child(cam)
 cam.position=Vector3(.7,7.5,4.25) if kind=="call" else Vector3(1.2,5.3,6.65)
 cam.look_at(Vector3(0,.38 if kind=="call" else .61,0),Vector3.UP);cam.current=true
 for i in range(3):
  var l=DirectionalLight3D.new();l.rotation_degrees=[Vector3(-52,-34,0),Vector3(-32,135,0),Vector3(-18,44,0)][i];l.light_color=[Color("#ffe3b1"),Color("#a4c6dd"),Color("#e1c8a5")][i];l.light_energy=[.84,.39,.28][i];l.shadow_enabled=(i==0 and preload("res://scripts/RitualPhysicalUI.gd").shadows());vp.add_child(l)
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
 PhysicalUI.install_surface(view,self,vp)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(witness);witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.name="PhysicalComponentCaption";caption.position=Vector2(7,3);caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#ead5a9"));caption.add_theme_color_override("font_shadow_color",Color("#0a1217"));caption.add_theme_constant_override("shadow_offset_y",1);caption.add_theme_constant_override("shadow_offset_x",1);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(caption)
 ready_model=true
 _restore()
 if not suggested.is_empty():selected=suggested[0]
 _caption();call_deferred("grab_focus")
# Reconcile the original rig directly from the durable State receipt. A new
# exposure does not import another model and SubViewport after each gesture.
func refresh_receipt(d:Dictionary):
 details=d.duplicate(true)
 locked=false;active=-1;hovered=-1;via_keys=false;value=0.;dial=0.;old_dial=0.;local_hint=""
 for j in range(parts.size()):parts[j].transform=base[j]
 if is_instance_valid(receiver_dial):receiver_dial.transform=receiver_dial_base
 suggested.clear();_suggest();_restore()
 if not suggested.is_empty():selected=suggested[0]
 vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 _caption();grab_focus()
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
func _suggest():
 var facts:Array=details.get("relations",[])
 var relation=str(details.get("mode","")).begins_with("relation:")
 if relation and not details.get("evidence",false):
  if details.site=="motel:wild61" and not facts.has("ground"):suggested=[1]
  else:suggested=[0]
  return
 var rules=preload("res://scripts/DirectExposure.gd")
 for command in rules.SITES[str(details.site)].sequence:
  if command in facts:continue
  if command=="inscribe":
   for i in range(choices.size()):suggested.append(7+i)
  else:suggested.append(COMMANDS.find(command))
  return
func _nearest(p:Vector2)->int:
 var best=-1;var dist=INF
 for i in range(parts.size()):
  if not enabled[i]:continue
  var d=PhysicalUI.hit_score(parts[i],cam,vp,size,p,point_for(i))
  if i in suggested and d<INF:d*=.8
  if d<dist:best=i;dist=d
 return best
func instruction()->String:
 if suggested.is_empty():return "Keep the field steady; finish the relation."
 if suggested.size()>1:return "Compare the observations. Drag the matching witness to the holder."
 var p=suggested[0]
 return labels[p]+("  ·  PRESS" if p in [1,6] else "  ·  DRAG TO MARK")
func _caption():
 if not ready_model:return
 var p=active if active>=0 else hovered if hovered>=0 else selected
 mouse_default_cursor_shape=Control.CURSOR_DRAG if active>=0 else Control.CURSOR_POINTING_HAND if hovered>=0 else Control.CURSOR_ARROW
 caption.text=local_hint if not local_hint.is_empty() else ("RELEASE AT MARK  /  "+str(roundi(value*100.0))+"%" if active>=0 and not active in [1,6] else "Inspect the three readings; choose the matching record." if suggested.size()>1 and hovered<0 and not via_keys else labels[p])
 witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var color=Color("#f3d59a")
 var p=active if active>=0 else hovered if hovered>=0 else selected
 for i in suggested:
  if i<0 or i>=parts.size():continue
  var at=point_for(i)
  witness.draw_arc(at,12,0,TAU,40,color,1.7,true)
  if i>=7 and i==p and (hovered>=0 or active>=0 or via_keys):
   PhysicalUI.tag(witness,at+Vector2(0,-26),str(choices[i-7][1]),color)
 if p>=0:
  var at=point_for(p)
  witness.draw_arc(at,10,0,TAU,40,Color("#f6e8c8"),1.4,true)
  if not p in [1,6] and (suggested.size()<=1 or hovered>=0 or active>=0 or via_keys):
   var dest=destination if active>=0 else _target(p,at)
   PhysicalUI.arrow(witness,start if active>=0 else at,dest,Color("#a8dfca"))
   if p>=7:PhysicalUI.tag(witness,dest+Vector2(0,9),"HOLDER",Color("#a8dfca"))
   elif p==4:PhysicalUI.tag(witness,dest+Vector2(0,9),"ALIGN",Color("#a8dfca"))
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
func _target(i:int,origin:Vector2)->Vector2:
 if i>=7:return point_world(slot.global_position+Vector3(0,.085,0))
 if i==4:return dial_target()
 if i in [1,6]:return origin
 var part=parts[i]
 var saved:Array[Transform3D]=[]
 for n in parts:saved.append(n.transform)
 var old_receiver=receiver_dial.transform if is_instance_valid(receiver_dial) else Transform3D.IDENTITY
 _pose(i,1.0)
 var end=point_for(i)
 for j in range(parts.size()):parts[j].transform=saved[j]
 if is_instance_valid(receiver_dial):receiver_dial.transform=old_receiver
 if end.distance_to(origin)<20:
  end=origin+Vector2(34,-10) if i==0 and kind=="threshold" else origin+Vector2(30,0)
 return end
func drag_target(i:int)->Vector2:
 return _target(i,point_for(i))
func dial_target()->Vector2:
 var p=parts[4].global_position
 return point_world(p+Vector3(-.38,.08,0))
func _move(pointer:Vector2):
 if active<0 or active in [1,6]:return
 var axis=destination-start
 value=clampf((pointer-start).dot(axis)/maxf(.01,axis.length_squared()),0,1)
 if pointer.distance_to(destination)<11:value=1.0
 if active==4:dial=value
 _pose(active,value);_caption()
func _begin(i:int,k:bool,pointer:Vector2=Vector2.INF):
 if i<0 or not enabled[i] or locked:return
 local_hint="";active=i;selected=i;via_keys=k;old_dial=dial;value=0.0
 initial_center=point_for(i)
 start=initial_center if k or pointer==Vector2.INF else pointer
 destination=_target(i,initial_center)
 if i<7 and i!=4:destination+=start-initial_center
 _caption()
func _cancel():
 if active<0:return
 var i=active
 if i==4:dial=old_dial;_pose(i,dial)
 elif i==0:_pose(i,1.0 if details.get("evidence",false) and (kind!="call" or not details.get("relations",[]).has("anchor")) else 0.0)
 elif i<7:_pose(i,1.0 if COMMANDS[i] in details.get("relations",[]) else 0.0)
 else:_pose(i,0)
 local_hint="Not seated yet. No exposure spent.";active=-1;via_keys=false;_caption()
func _emit(action:String):
 if locked:return
 locked=true;active=-1;via_keys=false;operated.emit(action)
func _finish(p:Vector2,keys:bool):
 if active<0:return
 var i=active
 if i in [1,6]:
  if keys or p.distance_to(start)<18:
   _pose(i,1.0)
   if low:_emit(COMMANDS[i])
   else:
    var t=create_tween();t.tween_interval(.12);t.tween_callback(func():_emit(COMMANDS[i]))
   return
 elif i==4:
  if value>=.75:
   _pose(i,1);_emit("attune");return
  _cancel();return
 elif value>=.72:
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
  if e.pressed:grab_focus();_begin(_nearest(e.position),false,e.position)
  elif active>=0:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false,e.position)
  elif active>=0:_move(e.position);_finish(e.position,false)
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
  var step=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:
   selected=posmod(selected+step,parts.size())
   while not enabled[selected]:selected=posmod(selected+step,parts.size())
  elif via_keys:
   value=clampf(value+step*.25,0.0,1.0)
   if active==4:dial=value
   _pose(active,value)
  _caption();accept_event()
