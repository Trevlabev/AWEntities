extends Control
## TACTILITY return-radio: local physical presentation, no state authority.
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
const MODEL="res://assets/ritual-live/tactility-radio-live.glb"
signal operated
signal exit_requested
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var needle:Node3D
var receiver:Node3D
var witness:Control
var light:DirectionalLight3D
var low_motion=false
var ready_model=false
var committed=false
var active=false
var hover=false
var base_receiver:Transform3D
var base_needle:Transform3D
func configure(low:bool):low_motion=low
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=FOCUS_ALL
 accessibility_name="Return radio receiver"
 accessibility_description="The needle moves with no station. Press the radio's receive knob, or Enter/A. Escape/B steps back."
 vp=SubViewport.new();vp.name="ReturnRadioViewport";vp.own_world_3d=true;PhysicalUI.configure_viewport(vp,size);add_child(vp)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(MODEL)
 if rig==null:return
 receiver=rig.find_child("Radio_Receive",true,false) as Node3D
 needle=rig.find_child("Radio_Pulse",true,false) as Node3D
 if receiver==null or needle==null:rig.free();rig=null;return
 vp.add_child(rig);rig.position=Vector3(-2.05,0,.56)
 for a in rig.find_children("*","AnimationPlayer",true,false):a.stop()
 base_receiver=receiver.transform;base_needle=needle.transform
 PhysicalUI.place_stage(rig,vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#11191b");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#bdd0cb");env.ambient_light_energy=.52
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL
 camera.size=maxf(2.0,4.30/maxf(1.0,size.x/size.y));camera.position=Vector3(0,7,3.9);camera.look_at(Vector3(0,.26,0),Vector3.UP);camera.current=true
 light=DirectionalLight3D.new();vp.add_child(light);light.rotation_degrees=Vector3(-50,-35,0);light.light_energy=.9;light.light_color=Color("#ffeacb")
 var fill=DirectionalLight3D.new();vp.add_child(fill);fill.rotation_degrees=Vector3(-28,135,0);fill.light_energy=.35;fill.light_color=Color("#a8cad0")
 var face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(PRESET_FULL_RECT);add_child(face)
 PhysicalUI.install_surface(face,self,vp)
 witness=Control.new();witness.mouse_filter=MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 ready_model=true;_redraw();call_deferred("grab_focus");call_deferred("_pulse")
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(witness):witness.queue_redraw()
func point_for()->Vector2:return PhysicalUI.screen(camera,vp,size,receiver.global_position+Vector3(0,.11,0))
func _draw_witness():
 if not ready_model or committed:return
 var p=point_for()
 witness.draw_arc(p,14,0,TAU,32,Color("#e6cb92"),1.5,true)
 PhysicalUI.tag(witness,p+Vector2(0,15),"RECEIVE",Color("#e6cb92"))
func _pulse():
 if not ready_model:return
 if low_motion:
  needle.position=base_needle.origin+Vector3(.275,0,0);_redraw();return
 # One local material cue, same beat as needle; no looping shader/viewport.
 for i in range(1,9):
  if not is_inside_tree() or committed:return
  var f=float(i)/8.0
  needle.position=base_needle.origin+Vector3(.55*sin(f*PI*.5),0,0)
  light.light_energy=.9-.27*sin(f*PI)
  _redraw();await get_tree().create_timer(.055).timeout
 light.light_energy=.9;_redraw()
func _receive():
 if committed or not ready_model:return
 committed=true;active=false;receiver.transform=base_receiver;receiver.rotate_y(-.56);_redraw()
 if not low_motion:await get_tree().create_timer(.16).timeout
 if is_inside_tree():operated.emit()
func _gui_input(e):
 if not ready_model or committed:return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if active:active=false;_redraw()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  _receive();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  var hit=PhysicalUI.hit_score(receiver,camera,vp,size,e.position,point_for())<INF
  if e.pressed:active=hit;grab_focus()
  elif active:
   active=false
   if hit:_receive()
  accept_event();return
 if e is InputEventScreenTouch:
  var hit=PhysicalUI.hit_score(receiver,camera,vp,size,e.position,point_for())<INF
  if e.pressed:active=hit
  elif active:
   active=false
   if hit:_receive()
  accept_event()
