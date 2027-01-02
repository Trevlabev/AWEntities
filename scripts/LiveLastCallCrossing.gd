extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Physical interaction at two distinct native crossing sites. Native State
## owns the exclusive route, bridge appearance and later boss modifiers.
signal operated(mode:String)
signal dismissed
signal cue_changed(text:String)
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
var mode=""
var vp:SubViewport
var camera:Camera3D
var rig:Node3D
var part:Node3D
var seat:Node3D
var cable_anchor:Node3D
var signal_lamp:MeshInstance3D
var lamp_material:StandardMaterial3D
var lamp_original:Material
var lamp_on=false
var marker:Control
var segments:Array[MeshInstance3D]=[]
var ready_model=false
var locked=false
var active=false
var keyboard=false
var progress=0.0
var start=Vector2.ZERO
var grab_offset=Vector2.ZERO
var original:Transform3D
func configure(kind:String):
 mode=kind
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="The Last Call / physical "+mode+" crossing"
 accessibility_description="Grip the "+("grounding clip and move to the copper seat" if mode=="ground" else "receiver tuner and rotate it toward the witness mark")+". For keyboard, Enter grips, arrows move, Enter releases. Escape cancels."
 vp=SubViewport.new();vp.name="LastCallCrossingViewport";vp.size=Vector2i(1000,420);vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#16201d");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#bac6b2");env.ambient_light_energy=.59
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=MATERIALS.load_model("res://assets/ritual-live/last-call-crossing-live.glb")
 if rig==null:return
 vp.add_child(rig);MATERIALS.apply(rig);PhysicalUI.place_stage(rig,vp)
 var ground=rig.find_child("LC_GroundModule",true,false) as Node3D
 var echo=rig.find_child("LC_EchoModule",true,false) as Node3D
 var clip=rig.find_child("LC_Clip",true,false) as Node3D
 cable_anchor=rig.find_child("LC_CableAnchor",true,false) as Node3D
 part=clip if mode=="ground" else rig.find_child("LC_Tuner",true,false) as Node3D
 seat=rig.find_child("LC_GroundSeat",true,false) as Node3D
 if ground==null or echo==null or clip==null or cable_anchor==null or part==null or seat==null:return
 original=part.global_transform
 ground.visible=mode=="ground";echo.visible=mode=="echo";clip.visible=ground.visible;cable_anchor.visible=ground.visible
 if mode=="echo":
  var lamp=rig.find_child("LC_Signal",true,false) as Node3D
  if lamp!=null:
   var meshes=lamp.find_children("*","MeshInstance3D",true,false)
   if not meshes.is_empty():
    signal_lamp=meshes[0]
    lamp_original=signal_lamp.get_active_material(0)
    lamp_material=StandardMaterial3D.new();lamp_material.albedo_color=Color("#273b33");lamp_material.emission_enabled=true
    lamp_material.emission=Color("#93dbb4");lamp_material.emission_energy_multiplier=0.
    signal_lamp.set_surface_override_material(0,lamp_material)
 else:
  for i in range(8):
   var mesh=CylinderMesh.new();mesh.top_radius=.038;mesh.bottom_radius=.038;mesh.radial_segments=16
   var mat=StandardMaterial3D.new();mat.albedo_color=Color("#514b39");mat.roughness=.92;mesh.material=mat
   var seg=MeshInstance3D.new();seg.mesh=mesh;rig.add_child(seg);segments.append(seg)
  cable()
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.70
 var x=-1.36 if mode=="ground" else 1.28
 camera.position=Vector3(x+.1,7.8,5.9);camera.look_at(Vector3(x,.40,0),Vector3.UP);camera.current=true
 for spec in [[Vector3(-50,-32,0),1.03,Color("#ffe1b5")],[Vector3(-33,137,0),.63,Color("#b1cfcd")],[Vector3(-25,45,0),.20,Color("#ccb995")]]:
  var light=DirectionalLight3D.new();vp.add_child(light);light.rotation_degrees=spec[0];light.light_energy=spec[1];light.light_color=spec[2]
 var view=TextureRect.new();view.texture=vp.get_texture();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_SCALE;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(view)
 PhysicalUI.install_surface(view,self,vp)
 marker=Control.new();marker.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(draw_focus)
 focus_entered.connect(redraw);focus_exited.connect(redraw)
 ready_model=true;redraw();call_deferred("grab_focus")
func cable():
 if segments.is_empty():return
 var a=cable_anchor.global_position;var b=part.to_global(Vector3(0,.04,.29))
 var pts:Array[Vector3]=[a]
 for i in range(1,8):
  var f=float(i)/8.;var p=a.lerp(b,f);p.z+=.21*sin(f*PI);p.y=maxf(.38,p.y);pts.append(p)
 pts.append(b)
 for i in range(8):
  var delta=pts[i+1]-pts[i];var seg=segments[i];seg.mesh.height=maxf(.001,delta.length());seg.global_position=(pts[i+1]+pts[i])*.5
  if delta.length()>.001:seg.global_basis=Basis.looking_at(delta.normalized(),Vector3.UP if absf(delta.normalized().dot(Vector3.UP))<.98 else Vector3.RIGHT)*Basis(Vector3.RIGHT,PI*.5)
func screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func part_point()->Vector2:return screen(part.global_position+Vector3(0,.17,0))
func destination()->Vector3:return seat.global_position+Vector3(0,.13,.19)
func target()->Vector2:return screen(destination()+Vector3(0,.07,0)) if mode=="ground" else screen(part.global_position+Vector3(.5,.18,0))
func redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(marker):marker.queue_redraw()
func draw_focus():
 if not ready_model or not has_focus() or locked:return
 marker.draw_rect(PhysicalUI.hit_bounds(part,camera,vp,size),Color("#dbbc7860"),false,1.2)
 if mode=="ground":
  if progress<.77:PhysicalUI.tag(marker,part_point()+Vector2(0,-25),"GROUND CLIP",Color("#dbbc78"))
  PhysicalUI.arrow(marker,part_point(),target(),Color("#8bc3a7"))
  PhysicalUI.tag(marker,target()+Vector2(0,19),"RELEASE TO CONNECT" if progress>=.77 else "COPPER POST",Color("#8bc3a7"))
 else:
  var from=start if active else part_point()
  PhysicalUI.arrow(marker,from,from+Vector2(45,0),Color("#8bc3a7"))
  PhysicalUI.tag(marker,part_point()+Vector2(0,-24),"TURN RIGHT TO WITNESS MARK",Color("#dbbc78"))
func set_progress(v:float):
 progress=clampf(v,0.,1.)
 if mode=="ground":
  part.global_position=original.origin.lerp(destination(),progress);cable()
 else:
  part.global_basis=Basis(Vector3.UP,-progress*PI*.5)*original.basis
  if is_instance_valid(signal_lamp) and lamp_material!=null:
   var lit=progress>=.77
   if lit!=lamp_on:
    lamp_on=lit
    lamp_material.albedo_color=Color("#93dbb4") if lit else Color("#273b33")
    lamp_material.emission_energy_multiplier=.5 if lit else 0.
 redraw()
func begin(p:Vector2,key:bool):
 if locked or active or PhysicalUI.hit_score(part,camera,vp,size,p,part_point())==INF:return
 active=true;keyboard=key;start=p;grab_offset=p-part_point();progress=0.;redraw()
 cue_changed.emit("Seat the existing clip on its copper ground post." if mode=="ground" else "Turn the receiver’s wheel until its index meets the reflected witness mark.")
func move(p:Vector2):
 if not active or keyboard:return
 if mode=="ground":
  var dir=target()-(start-grab_offset)
  if dir.length_squared()>1.:set_progress((p-start).dot(dir)/dir.length_squared())
 else:set_progress(maxf(p.x-start.x,p.y-start.y)/45.)
func cancel():
 active=false;keyboard=false;set_progress(0.)
func release(p:Vector2):
 if not active:return
 if progress>=.77 and (mode!="ground" or keyboard or (p-grab_offset).distance_to(target())<24.):
  set_progress(1.);active=false;locked=true;operated.emit(mode)
 else:
  cancel();cue_changed.emit("The line remains unchanged. Nothing was committed.")
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  move(e.position);accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();begin(e.position,false)
  elif active:move(e.position);release(e.position)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:grab_focus();begin(e.position,false)
  elif active:move(e.position);release(e.position)
  accept_event();return
 if e is InputEventScreenDrag and active:move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if active:cancel()
  else:dismissed.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  if active and keyboard:set_progress(progress+.36)
  accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if not active:begin(part_point(),true)
  elif keyboard:release(target())
  accept_event()
