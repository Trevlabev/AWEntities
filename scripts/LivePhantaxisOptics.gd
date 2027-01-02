extends Control
## A physical witness carriage. The independent body never moves; the
## reflected observation moves with the lens. Only the separate contact
## submits the already-authoritative AstralTopology choice.
signal operated(choice:String,draft:Array)
signal exit_requested
signal reading_changed(text:String)
const CUE="Move the brass lens carriage across both witnesses. One image follows your viewpoint; the other holds. Slide to the stable observation and press RECORD."
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var parts:Array[Node3D]=[]
var bases:Array[Transform3D]=[]
var echo:Node3D
var echo_home:Transform3D
var body:Node3D
var body_home:Transform3D
var face:TextureRect
var witness:Control
var caption:Label
var detent=0
var value=0.0
var origin=0
var active=-1
var selected=0
var hovered=-1
var keyboard=false
var low_motion=false
var ready_model=false
var committed=false
func configure(draft:Array=[],low:bool=false):
 low_motion=low
 detent=clampi(int(draft[0]),-1,1) if not draft.is_empty() else 0
 value=float(detent)
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Phantaxis physical optical witness"
 accessibility_description=CUE+" Use arrows to select lens or record contact. Enter grips. Move with arrows, Enter releases or presses. Escape cancels or steps back."
 vp=SubViewport.new();vp.name="PhantaxisLiveViewport";vp.size=Vector2i(840,380);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#10171b");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#a8c4cd");env.ambient_light_energy=.55
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var mats=preload("res://scripts/LiveObjectMaterials.gd")
 rig=mats.load_model("res://assets/ritual-live/phantaxis-optics-live.glb")
 if rig==null:_fault("The optical witness could not be opened.");return
 vp.add_child(rig);mats.apply(rig)
 for n in ["PW_Lens","PW_Seal"]:
  var part=rig.find_child(n,true,false) as Node3D
  if part==null:_fault("A required physical component is unavailable.");return
  parts.append(part);bases.append(part.transform)
 echo=rig.find_child("PW_Echo",true,false) as Node3D;body=rig.find_child("PW_Body",true,false) as Node3D
 if echo==null or body==null:_fault("The separate witnesses are unavailable.");return
 echo_home=echo.transform;body_home=body.transform
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.6
 camera.position=Vector3(.35,7.6,5.6);camera.look_at(Vector3(0,.36,0),Vector3.UP);camera.current=true
 for d in [[Vector3(-53,-32,0),1.0,Color("#ffe7ba")],[Vector3(-32,137,0),.55,Color("#a2c8d8")],[Vector3(-20,48,0),.30,Color("#d8bd8a")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=d[0];l.light_energy=d[1];l.light_color=d[2]
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.position=Vector2(8,5);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#ead6ae"));add_child(caption)
 ready_model=true;_pose(value);_caption();call_deferred("grab_focus")
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(10,45);add_child(l)
func _pose(v:float):
 value=clampf(v,-1.0,1.0)
 parts[0].transform=bases[0];parts[0].position.x+=1.27*value
 # The left visual surface is a physically articulated projection carrier.
 # Its relation to the source changes with the observer, not with a text answer.
 echo.transform=echo_home;echo.position.x+=.23*value;echo.position.y+=.12*absf(value);echo.rotate_y(-.34*value)
 body.transform=body_home
 _redraw()
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(witness):witness.queue_redraw()
func echo_offset()->Vector3:return echo.position-echo_home.origin if is_instance_valid(echo) else Vector3.ZERO
func screen_from_world(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func point_for(i:int)->Vector2:
 return screen_from_world(parts[i].global_position+Vector3(0,.28 if i==0 else .16,0))
func detent_point(v:int)->Vector2:
 var p=parts[0].global_position+Vector3(1.27*(float(v)-value),.28,0)
 return screen_from_world(p)
func _nearest(p:Vector2)->int:
 var best=-1;var dist=INF
 for i in range(parts.size()):
  var d=p.distance_to(point_for(i))
  if d<(37.0 if i==0 else 24.0) and d<dist:best=i;dist=d
 return best
func _caption():
 if not is_instance_valid(caption):return
 var focus=active if active>=0 else hovered if hovered>=0 else selected
 caption.text="SURVEY LENS  /  SLIDE" if focus==0 else "INDEPENDENT RECORD CONTACT"
 if is_instance_valid(witness):witness.queue_redraw()
func _draw_witness():
 if not ready_model:return
 var i=active if active>=0 else hovered if hovered>=0 else selected if has_focus() else -1
 if i>=0:witness.draw_arc(point_for(i),24 if i==0 else 13,-PI*.9,PI*.9,44,Color("#dcc08c"),1.2,true)
func _reading()->String:
 if detent<0:return "A travels with the observing lens. Its image is displaced; it is not the independent source."
 if detent>0:return "B holds its position when you move the lens. The reflected image shifts independently."
 return CUE
func _begin(i:int,k:bool):
 if i<0 or committed:return
 active=i;selected=i;keyboard=k;origin=detent;_caption()
func _move(p:Vector2):
 if active!=0:return
 var center=detent_point(0);var right=detent_point(1);var delta=right-center
 _pose((p-center).dot(delta)/maxf(.01,delta.length_squared()))
func _cancel():
 if active==0:_pose(float(origin))
 active=-1;keyboard=false;_caption()
func _finish(p:Vector2,k:bool):
 if active<0:return
 var i=active;active=-1;keyboard=false
 if i==0:
  detent=1 if value>.73 else -1 if value<-.73 else 0 if absf(value)<.23 else origin
  _pose(float(detent));reading_changed.emit(_reading());_caption();return
 if not k and p.distance_to(point_for(1))>24:return
 if detent==0:reading_changed.emit("Move the lens to one of the two physical viewpoints before recording.");return
 parts[1].transform=bases[1];parts[1].position.y-=.06;_redraw();committed=true
 var choice="reflection" if detent==1 else "force"
 if low_motion:operated.emit(choice,[detent])
 else:
  var tw=create_tween();tw.tween_interval(.12);tw.tween_callback(func():operated.emit(choice,[detent]))
func _gui_input(e:InputEvent):
 if not ready_model or committed:return
 if e is InputEventMouseMotion:
  hovered=_nearest(e.position)
  if active>=0 and not keyboard:_move(e.position)
  _caption();accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),false)
  elif active>=0:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false)
  else:_move(e.position);_finish(e.position,false)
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
  var dir=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selected=posmod(selected+dir,parts.size())
  elif active==0 and keyboard:_pose(value+dir)
  _caption();accept_event()
