extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## The three guests' plates are witnesses, never movable inventory.
## The door is a physical hinged object; the parent alone may commit the native refuge.
signal opened
signal dismissed
signal cue_changed(text:String)
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
const GUESTS=["NOOR","INEZ","CAL"]
var vp:SubViewport
var camera:Camera3D
var rig:Node3D
var door:Node3D
var places:Array[Node3D]=[]
var focus_marker:Control
var ready_model=false
var active=false
var keyboard=false
var locked=false
var selected=3
var start=Vector2.ZERO
var resting:Basis
var progress=0.0
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Room Twelve / three places and doorway"
 accessibility_description="Inspect the three named place settings without moving them. Select the door with arrows. Enter grips the handle, directional input opens it, Enter releases. Escape cancels or steps back."
 vp=SubViewport.new();vp.name="RefugeViewport";vp.size=Vector2i(1000,400);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#181c18");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#c3bcac");env.ambient_light_energy=.55
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=MATERIALS.load_model("res://assets/ritual-live/refuge-three-places-live.glb")
 if rig==null:return
 vp.add_child(rig);MATERIALS.apply(rig);PhysicalUI.place_stage(rig,vp)
 door=rig.find_child("REF_Door",true,false) as Node3D
 if door==null:return
 resting=door.basis
 for guest in GUESTS:
  var obj=rig.find_child("REF_Place"+guest,true,false) as Node3D
  if obj==null:return
  places.append(obj)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=4.65;camera.position=Vector3(1.6,8.5,9.5);camera.look_at(Vector3(.85,.65,-.1),Vector3.UP);camera.current=true
 for spec in [[Vector3(-50,-32,0),1.0,Color("#ffe0b6")],[Vector3(-30,140,0),.50,Color("#b7cdd0")],[Vector3(-26,40,0),.24,Color("#c7ac84")]]:
  var light=DirectionalLight3D.new();vp.add_child(light);light.rotation_degrees=spec[0];light.light_energy=spec[1];light.light_color=spec[2]
 var view=TextureRect.new();view.texture=vp.get_texture();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_SCALE;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(view)
 PhysicalUI.install_surface(view,self,vp)
 focus_marker=Control.new();focus_marker.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;focus_marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;focus_marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(focus_marker);focus_marker.draw.connect(draw_focus)
 focus_entered.connect(redraw);focus_exited.connect(redraw)
 ready_model=true;redraw();call_deferred("grab_focus")
func screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func point(i:int)->Vector2:
 if i==3:return screen(door.to_global(Vector3(1.22,.61,.145)))
 return screen(places[i].global_position+Vector3(0,.12,0))
func nearest(p:Vector2)->int:
 var closest=-1;var dist=INF
 for i in range(4):
  var d=PhysicalUI.hit_score(door if i==3 else places[i],camera,vp,size,p,point(i))
  if d<dist:dist=d;closest=i
 return closest
func redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(focus_marker):focus_marker.queue_redraw()
func draw_focus():
 if not ready_model or not has_focus() or locked:return
 if selected==3:
  var from=start if active else point(3)
  PhysicalUI.arrow(focus_marker,from,from-Vector2(55,0),Color("#dcc48f"))
  PhysicalUI.tag(focus_marker,point(3)+Vector2(0,18),"PULL HANDLE LEFT",Color("#dcc48f"))
 else:
  focus_marker.draw_rect(PhysicalUI.hit_bounds(places[selected],camera,vp,size),Color("#c4b47d60"),false,1.2)
  PhysicalUI.tag(focus_marker, point(selected)+Vector2(0,-23), GUESTS[selected]+" / OBSERVE",Color("#c4b47d"))
func observe(i:int):
 cue_changed.emit(GUESTS[i].capitalize()+"'s place remains untouched. All three guests intended to leave together.")
func begin(i:int,p:Vector2,key:bool):
 if i<0 or locked:return
 selected=i;redraw()
 if i<3:observe(i);return
 active=true;keyboard=key;start=p;progress=0.0;cue_changed.emit("Pull the handle left or down until the door opens. Leave the three settings untouched.")
func set_progress(p:float):
 progress=clampf(p,0.,1.);door.basis=Basis(Vector3.UP,-progress*1.13)*resting;redraw()
func move(p:Vector2):
 if active and not keyboard:set_progress(maxf(p.y-start.y,start.x-p.x)/55.)
func cancel_drag():
 active=false;keyboard=false;set_progress(0.)
func release():
 if not active:return
 active=false;keyboard=false
 if progress>=.66:
  locked=true;set_progress(1.0);opened.emit()
 else:
  set_progress(0.);cue_changed.emit("The door is still closed. Nothing has changed.")
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  if active:move(e.position)
  else:
   var i=nearest(e.position)
   if i>=0:selected=i;redraw()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();begin(nearest(e.position),e.position,false)
  elif active:move(e.position);release()
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:grab_focus();begin(nearest(e.position),e.position,false)
  elif active:move(e.position);release()
  accept_event();return
 if e is InputEventScreenDrag and active:move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if active:cancel_drag()
  else:dismissed.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  if active and keyboard:set_progress(progress+.36)
  elif not active:
   var d=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
   selected=posmod(selected+d,4);redraw()
  accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if active and keyboard:release()
  elif not active:begin(selected,point(selected),true)
  accept_event()
