extends Control
## A three-stage physical intervention with Inez's letter, Cal's recording, and
## the actual refuge. Each completed gesture requests an existing native receipt.
signal operated(choice:String)
signal exit_requested
const MODES=["letter","recording","refuge"]
const CORRECT=["letter","recording","refuge"]
const WRONG=["remove","erase","collapse"]
const INSTRUCTIONS=[
 "Inez’s postcard returned to the desk. Her luggage stayed put. Her choice about the letter was never made.",
 "Cal’s apology repeated with the screen unpowered. His live voice is a separate signal.",
 "The guests chose this refuge. The carrier repeats their old intentions. The exit is still open."
]
const HINTS=[
 ["Postcard • lift and drag","Postcard • lift and drag"],
 ["Recorded echo • pull the plug","Cal’s microphone • pull the plug"],
 ["Carrier switch • throw the lever","Refuge door • move the door"]
]
var stage=0
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var parts:Array[Node3D]=[]
var origin:Array[Transform3D]=[]
var face:TextureRect
var witness:Control
var caption:Label
var ready_model=false
var committed=false
var selection=0
var active=-1
var value=0.0
var keyboard=false
var start=Vector2.ZERO
var finish=Vector2.ZERO
func configure(value_stage:int,low:bool):
 stage=clampi(value_stage,0,2);low_motion=low
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Channel Zero / "+MODES[stage]+" physical examination"
 accessibility_description=INSTRUCTIONS[stage]+" Select parts with arrows. Enter begins manipulation, arrows move, Enter releases. Escape cancels or steps back."
 vp=SubViewport.new();vp.name="CarrierViewport";vp.size=Vector2i(840,350);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#1b1817");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b9b4a5");env.ambient_light_energy=.55
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model("res://assets/ritual-live/"+MODES[stage]+"-carrier-live.glb")
 if rig==null:_fault("The physical witness object could not be opened.");return
 vp.add_child(rig);preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 var names=[["CARRIER_Card"],["CARRIER_Recording","CARRIER_Live"],["CARRIER_Isolate","CARRIER_Door"]][stage]
 for n in names:
  var part=rig.find_child(n,true,false) as Node3D
  if part==null:_fault("A required component is unavailable.");return
  parts.append(part);origin.append(part.transform)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.75
 camera.position=Vector3(.3,8.0,6.1);camera.look_at(Vector3(0,.67 if stage==2 else .4,0),Vector3.UP);camera.current=true
 for spec in [[Vector3(-53,-32,0),1.0,Color("#ffe1b5")],[Vector3(-32,137,0),.48,Color("#a2c8d8")],[Vector3(-20,48,0),.30,Color("#e5b57c")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=spec[0];l.light_energy=spec[1];l.light_color=spec[2]
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.position=Vector2(7,4);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",9);caption.add_theme_color_override("font_color",Color("#f2ddb2"));add_child(caption)
 ready_model=true;_caption();call_deferred("grab_focus")
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(10,45);add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func _component(i:int)->int:return 0 if stage==0 else i
func part_point(i:int)->Vector2:
 var p=parts[_component(i)].global_position
 if stage==0:return _screen(p+Vector3(0,.05,0))
 if stage==1:return _screen(p+Vector3(0,.02,.16))
 if i==0:return _screen(p+Vector3(0,.34,0))
 return _screen(parts[1].to_global(Vector3(1.07,.65,.12)))
func target_point(i:int)->Vector2:
 if stage==0:return _screen(Vector3(1.48 if i==0 else -1.48,.41 if i==0 else .84,-.08 if i==0 else -.10))
 if stage==1:return _screen(parts[i].global_position+Vector3(0,.02,.80))
 if i==0:return part_point(i)+Vector2(0,36)
 return _screen(Vector3(1.76,.99,-.35))
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(witness):witness.queue_redraw()
func _draw_witness():
 if not ready_model or committed:return
 if has_focus() or active>=0:
  var point=start if active>=0 else part_point(selection)
  witness.draw_arc(point,15 if stage==0 else 14,-PI*.95,PI*.95,36,Color("#d8b477"),1,true)
  if active>=0:witness.draw_dashed_line(start,finish,Color("#cfbb8480"),1.0,5.0,true)
func _caption():
 if not is_instance_valid(caption):return
 caption.text=HINTS[stage][selection];_redraw()
func _nearest(p:Vector2)->int:
 if stage==0:return 0 if p.distance_to(part_point(0))<49 else -1
 var a=p.distance_to(part_point(0));var b=p.distance_to(part_point(1))
 return 0 if a<=b and a<40 else 1 if b<40 else -1
func _begin(i:int,k:bool):
 if i<0 or committed:return
 active=i;selection=i;keyboard=k;value=0;start=part_point(i);finish=target_point(i);_caption()
func _pose(i:int,v:float):
 var p=parts[_component(i)];p.transform=origin[_component(i)]
 if stage==0:
  var to=Vector3(1.48 if i==0 else -1.48,.41 if i==0 else .84,-.08 if i==0 else -.10)
  p.position=p.position.lerp(to,v)+Vector3(0,.22*sin(v*PI),0)
 elif stage==1:p.position.z+=.64*v
 elif i==0:p.rotate_x(.99*v)
 else:p.rotate_y(deg_to_rad(78*v))
 _redraw()
func _move(p:Vector2):
 if active<0:return
 if stage==0 and not keyboard:
  active=0 if p.x>=start.x else 1;selection=active
  # Target comes from fixed physical slot, not a button.
  finish=target_point(active)
 var direction=finish-start
 value=clampf((p-start).dot(direction)/maxf(direction.length_squared(),1.0),0,1)
 _pose(active,value);_caption()
func _cancel():
 if active>=0:_pose(active,0)
 active=-1;keyboard=false;value=0;_caption()
func _silence_radio():
 # The physical lever breaks the receiving circuit. The door stays untouched.
 for n in rig.find_children("*","MeshInstance3D",true,false):
  if not (str(n.name).begins_with("Amber_tuner_face") or str(n.name).begins_with("Vacuum_tube_cage") or str(n.name).begins_with("Amber tuner face") or str(n.name).begins_with("Vacuum tube cage")):continue
  for i in range(n.mesh.get_surface_count()):
   var src=n.get_active_material(i)
   if src is StandardMaterial3D:
    var material=src.duplicate() as StandardMaterial3D
    material.albedo_color=Color("#372411");material.emission_enabled=false;n.set_surface_override_material(i,material)
 _redraw()
func _release(p:Vector2,k:bool):
 if active<0:return
 var i=active
 if value<.84 or (not k and p.distance_to(finish)>30):
  _cancel();return
 _pose(i,1.0);active=-1;keyboard=false;committed=true;_redraw()
 var result=CORRECT[stage] if i==0 else WRONG[stage]
 if i==0 and stage==2:_silence_radio()
 if low_motion:operated.emit(result)
 else:
  var tw=create_tween();tw.tween_interval(.55);tw.tween_callback(func():operated.emit(result))
func _gui_input(e:InputEvent):
 if not ready_model or committed:return
 if e is InputEventMouseMotion:
  if active>=0 and not keyboard:_move(e.position)
  else:
   var i=_nearest(e.position)
   if i>=0:selection=i;_caption()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),false)
  elif active>=0:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false)
  else:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and active>=0:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active<0:_begin(selection,true)
  else:_release(finish,true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var dir=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selection=posmod(selection+dir,2)
  elif keyboard:
   value=clampf(value+dir*.25,0,1);_pose(active,value)
  _caption();accept_event()
