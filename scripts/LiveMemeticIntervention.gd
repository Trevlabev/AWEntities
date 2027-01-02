extends Control
## Four native relation experiments realized as articulated physical objects.
## State owns receipts, progression and scene transformations; the local
## apparatus can be reset/canceled without modifying the saved case.
signal operated(action:String)
signal cue_changed(text:String)
signal exit_requested
signal ready_changed(ready:bool)
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
var mode=""
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var face:TextureRect
var marker:Control
var nodes:Dictionary={}
var origins:Dictionary={}
var controls:Array[String]=[]
var ready_model=false
var locked=false
var aligned=false
var selected=-1
var gain=1.0
var reference_ready=false
var active=""
var keyboard=false
var focus=0
var destination=0
var start_world=Vector3.ZERO
var start=Vector2.ZERO
var dragged=false
var initial_gain=1.0
var cable_segments:Array[MeshInstance3D]=[]
var chorus_player:AudioStreamPlayer
var witness_player:AudioStreamPlayer
var base_gain=-80.0
var suspended=false
var chorus_scale=Vector3.ONE
var mask_origin=Vector3.ZERO
var tactility_chorus=false
var horn_nodes:Array[Node3D]=[]
var horn_origins:Array[Transform3D]=[]
var fader_offset=Vector3.ZERO
var mask_transform=Transform3D.IDENTITY
const RECONSTRUCTED_CHORUS="res://assets/ritual-live/tactility-chorus-live.glb"
func configure(kind:String,reduce:bool=false):
 mode=kind;low_motion=reduce
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="DEAD AIR / "+mode+" direct physical experiment"
 accessibility_description="Use arrow keys to select a physical object; Enter grips or presses. Move with arrows, Enter places. Escape cancels or leaves."
 vp=SubViewport.new();vp.name="MemeticPhysicalViewport";vp.size=Vector2i(maxi(640,roundi(size.x*2)),maxi(300,roundi(size.y*2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#17201f");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b5c6ba");env.ambient_light_energy=.55
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 if mode=="assembly":
  rig=MATERIALS.load_model(RECONSTRUCTED_CHORUS)
  if rig!=null:
   tactility_chorus=true
   for n in ["MA_Fader","MA_FaderL","MA_FaderR","MA_Play","MA_Record","MA_Chorus","MA_Witness","MA_Mask","Left","Right"]:
    if rig.find_child(n,true,false)==null:tactility_chorus=false;break
   if not tactility_chorus:rig.free();rig=null
 if rig==null:rig=MATERIALS.load_model("res://assets/ritual-live/dead-air-"+mode+"-live.glb")
 if rig==null:_fault("This physical apparatus could not be opened.");return
 vp.add_child(rig)
 if tactility_chorus:
  for a in rig.find_children("*","AnimationPlayer",true,false):a.stop()
 else:MATERIALS.apply(rig)
 var names:Array=[]
 match mode:
  "approach":names=["MA_Overlay","MA_Plate0","MA_Plate1","MA_Pin","MA_Dest0","MA_Dest1","MA_Record"];controls.assign(["MA_Overlay","MA_Pin","MA_Record"])
  "assembly":names=["MA_Fader","MA_FaderL","MA_FaderR","MA_Play","MA_Record","MA_Chorus","MA_Witness","MA_Mask"];controls.assign(["MA_Fader","MA_Play","MA_Record"])
  "threshold":names=["MA_Probe","MA_Dest0","MA_Dest1","MA_LeadAnchor","MA_Record"];controls.assign(["MA_Probe","MA_Record"])
  "interior":names=["MA_Pin","MA_Dest0","MA_Dest1","MA_Membrane0","MA_Membrane1","MA_Record"];controls.assign(["MA_Pin","MA_Record"])
 for name in names:
  var node=rig.find_child(name,true,false) as Node3D
  if node==null:_fault("Missing physical component: "+name);return
  nodes[name]=node;origins[name]=node.transform
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.94 if mode!="interior" else 3.15;camera.position=Vector3(.2,7.4,6.4);camera.look_at(Vector3(0,.39,0),Vector3.UP);camera.current=true
 if tactility_chorus:
  camera.size=maxf(3.4,7.15/maxf(1.0,size.x/size.y));camera.position=Vector3(0,10,3.9);camera.look_at(Vector3(0,.28,0),Vector3.UP)
 for s in [[Vector3(-52,-32,0),1.04,Color("#ffe2b7")],[Vector3(-32,132,0),.49,Color("#b0d5d7")],[Vector3(-20,45,0),.26,Color("#ccb58e")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=s[0];l.light_energy=s[1];l.light_color=s[2]
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 if mode=="assembly":
  chorus_scale=nodes.MA_Chorus.scale;mask_origin=nodes.MA_Mask.global_position
  if tactility_chorus:
   for name in ["Left","MA_Chorus","Right"]:
    var n=rig.find_child(name,true,false) as Node3D
    horn_nodes.append(n);horn_origins.append(n.transform)
   fader_offset=nodes.MA_Fader.global_position-nodes.MA_FaderR.global_position
   mask_transform=nodes.MA_Mask.transform
   _set_gain(1.0)
 if mode=="threshold":
  for i in range(5):
   var m=CylinderMesh.new();m.top_radius=.045;m.bottom_radius=.045;m.radial_segments=12
   var mat=StandardMaterial3D.new();mat.albedo_color=Color("#a7814f");mat.roughness=.8;m.material=mat
   var segment=MeshInstance3D.new();segment.mesh=m;rig.add_child(segment);cable_segments.append(segment)
  _cable()
 focus_entered.connect(_redraw_marker);focus_exited.connect(_redraw_marker)
 ready_model=true;_redraw();call_deferred("grab_focus")
func configure_audio(effects_db:float,paused:bool):
 if mode!="assembly":return
 base_gain=effects_db-6.0 if effects_db>-60 else -80.0;suspended=paused
 chorus_player=AudioStreamPlayer.new();chorus_player.name="CollectiveVocalSample";chorus_player.stream=load("res://assets/sfx/morrowcall-polyphonic-swell.wav")
 witness_player=AudioStreamPlayer.new();witness_player.name="IndependentVocalSample";witness_player.stream=load("res://assets/sfx/acoustica-vox-replication.wav")
 add_child(chorus_player);add_child(witness_player);sync_audio()
func sync_audio():
 if not is_instance_valid(chorus_player) or not is_instance_valid(witness_player):return
 chorus_player.volume_db=maxf(-80.,base_gain+linear_to_db(maxf(.001,gain)))
 witness_player.volume_db=maxf(-80.,base_gain-13.)
func audition():
 if base_gain<=-80 or locked or suspended:return
 if is_instance_valid(chorus_player) and is_instance_valid(witness_player):
  sync_audio();chorus_player.play();witness_player.play()
func _notification(what:int):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_FOCUS_IN:
  suspended=what==NOTIFICATION_APPLICATION_FOCUS_OUT
  if is_instance_valid(chorus_player):chorus_player.stream_paused=suspended
  if is_instance_valid(witness_player):witness_player.stream_paused=suspended
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(9,25);l.size=Vector2(size.x-18,45);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func _world(name:String)->Vector3:
 var node:Node3D=nodes[name]
 return node.to_global(Vector3(0,.09,0))
func part_point(name:String)->Vector2:return _screen(_world(name)) if nodes.has(name) else Vector2.ZERO
func drop_world(index:int=0)->Vector3:
 if active=="MA_Overlay":return nodes.MA_Plate0.global_position+Vector3(0,.16,0)
 if mode=="assembly":return nodes["MA_FaderL" if index==0 else "MA_FaderR"].global_position
 var n:Node3D=nodes["MA_Dest"+str(clampi(index,0,1))]
 if mode=="threshold":return n.global_position+Vector3(0,.18,0)
 return n.global_position
func drop_point(index:int=0)->Vector2:return _screen(drop_world(index)+Vector3(0,.09,0))
func overlay_point()->Vector2:return _screen(nodes.MA_Plate0.global_position+Vector3(0,.25,0))
func fader_point(index:int)->Vector2:return _screen(nodes["MA_FaderL" if index==0 else "MA_FaderR"].global_position+Vector3(0,.09,0))

func can_confirm()->bool:
 return reference_ready if mode=="assembly" else selected>=0 and (aligned or mode!="approach")
func _available(n:String)->bool:
 if mode=="approach":
  if n=="MA_Overlay":return not aligned
  if n=="MA_Pin":return aligned
 return true
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for n in controls:
  if not _available(n):continue
  var d=p.distance_to(part_point(n));var radius=46.0 if n=="MA_Overlay" else 25.0 if n in ["MA_Record","MA_Play"] else 34.0
  if d<dist and d<radius:dist=d;best=n
 return best
func _nearest_dest(p:Vector2)->int:
 var a=p.distance_to(drop_point(0));var b=p.distance_to(drop_point(1))
 return 0 if a<b and a<54.0 else 1 if b<54.0 else -1
# Legible instrument readings live over the authored physical parts, not in
# a separate answer menu. The labels never intercept pointer input.
func _readout(anchor:Vector2,text:String,above:bool=true,tint:Color=Color("#e1d8b9")):
 var font=ThemeDB.fallback_font;var font_size=9
 var w=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x+10.0
 var at=Vector2(clampf(anchor.x-w*.5,3,maxf(3,size.x-w-3)),clampf(anchor.y+(-26.0 if above else 15.0),3,size.y-17.0))
 var box=Rect2(at,Vector2(w,15))
 marker.draw_rect(box,Color("#111b1ceb"));marker.draw_rect(box,Color("#8b9271"),false,.7)
 marker.draw_line(anchor,Vector2(clampf(anchor.x,at.x,at.x+w),at.y+(15.0 if above else 0.0)),Color("#b1a77c95"),.7,true)
 marker.draw_string(font,at+Vector2(5,11),text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,tint)
func _strip(text:String,at:Vector2,tint:Color=Color("#e1d8b9")):
 var font=ThemeDB.fallback_font
 marker.draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,9,tint)
func _readings():
 match mode:
  "approach":
   _readout(part_point("MA_Plate0"),"ORIGINAL: 2 MI",true)
   _readout(part_point("MA_Plate1"),"COPY: 0 MI",true)
   _strip("THEO'S ROAD SURVEY: TWO MILES TO LISTENING WOODS",Vector2(9,size.y-8))
   if aligned:
    _readout(part_point("MA_Dest0"),"ROAD CONTINUES",false)
    _readout(part_point("MA_Dest1"),"ROADSIDE",false)
  "assembly":
   _strip("WITNESS MASKED BY CHORUS" if gain>.25 else "SEPARATE WITNESS: ‘I WAS NOT THERE’",Vector2(9,11))
   _readout(part_point("MA_Chorus"),"CHORUS %d%%"%roundi(gain*100),true)
   _readout(part_point("MA_Witness"),"WITNESS / FIXED",true)
   var y=size.y-12.0
   marker.draw_rect(Rect2(9,y-5,78,5),Color("#54625e"));marker.draw_rect(Rect2(9,y-5,78*gain,5),Color("#ccab68"))
   marker.draw_rect(Rect2(102,y-5,20,5),Color("#82bfa0"))
   _strip("MASKED" if gain>.25 else "SEPARATE READING",Vector2(131,y),Color("#efc180") if gain>.25 else Color("#a4d9b1"))
  "threshold":
   _readout(part_point("MA_Dest0"),"MUNICIPAL / OPEN",true)
   _readout(part_point("MA_Dest1"),"BATTERY / LIVE",true)
   _strip("MAIN CUTOUT OPEN · INDEPENDENT BATTERY TICKING",Vector2(9,size.y-8))
  "interior":
   _readout(part_point("MA_Dest0"),"PREDICTED APERTURE",true)
   _readout(part_point("MA_Dest1"),"ALTERNATIVE",true)
   _strip("COMPARE THE MEMBRANES WHEN THE PIN IS PLACED",Vector2(9,size.y-8))
func _draw_marker():
 if not ready_model:return
 _readings()
 if locked or not has_focus():return
 var key=active if not active.is_empty() else controls[focus]
 var at=part_point(key);marker.draw_arc(at,16 if key in ["MA_Record","MA_Play"] else 20,-PI*.96,PI*.96,32,Color("#e0bf83"),1.0,true)
 if not active.is_empty() and not key in ["MA_Record","MA_Play"]:
  var to=drop_point(destination);marker.draw_arc(to,23,-PI,PI,32,Color("#82bfa0"),1.0,true);marker.draw_dashed_line(at,to,Color("#b7c3a095"),1.0,5.0,true)
func _redraw_marker():
 if is_instance_valid(marker):marker.queue_redraw()
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 _redraw_marker()
func _hint(t:String):
 cue_changed.emit(t);_redraw_marker()
func _cable():
 if cable_segments.is_empty():return
 var a:Vector3=nodes.MA_LeadAnchor.global_position;var b:Vector3=nodes.MA_Probe.global_position+Vector3(0,.16,0)
 var pts:Array[Vector3]=[a]
 for i in range(1,5):
  var t=float(i)/5.;var v=a.lerp(b,t);v.z+=.35*sin(t*PI);v.y=maxf(v.y,.35);pts.append(v)
 pts.append(b)
 for i in range(5):
  var seg=cable_segments[i];var d=pts[i+1]-pts[i];seg.mesh.height=maxf(.001,d.length());seg.global_position=(pts[i+1]+pts[i])*.5
  if d.length()>.001:seg.global_basis=Basis.looking_at(d.normalized(),Vector3.UP if absf(d.normalized().dot(Vector3.UP))<.97 else Vector3.RIGHT)*Basis(Vector3.RIGHT,PI*.5)
func _set_gain(v:float):
 gain=clampf(v,0.,1.)
 if tactility_chorus and absf(gain-.25)<.00001:gain=.25 # exact projected stop, not a forgiving wrong answer
 nodes.MA_Fader.global_position=nodes.MA_FaderL.global_position.lerp(nodes.MA_FaderR.global_position,gain)+fader_offset
 if tactility_chorus:
  # Sample the original three authored horn scale tracks independently.
  # The separate witness horn never changes, only the masking chorus.
  for i in range(horn_nodes.size()):
   var n=horn_nodes[i];n.transform=horn_origins[i];var sc=n.scale
   sc.z*=lerpf(.81,1.0,gain);n.scale=sc
  var progress=clampf((1.0-gain)/.75,0.0,1.0)
  var mask=nodes.MA_Mask as Node3D
  mask.transform=mask_transform
  mask.translate(Vector3(0,0,-.17*progress));var msc=mask.scale;msc.z*=lerpf(1.0,.001,progress);mask.scale=msc
  mask.visible=gain>.25
 else:
  var sc=chorus_scale;sc.z=maxf(.06,chorus_scale.z*gain);nodes.MA_Chorus.scale=sc
  nodes.MA_Mask.global_position=mask_origin+Vector3(0,-.34*(1.0-gain),0)
 sync_audio();_redraw()
func _membrane_response(index:int):
 if mode!="interior":return
 for i in range(2):
  var n:Node3D=nodes["MA_Membrane"+str(i)];n.transform=origins["MA_Membrane"+str(i)]
  if i==index:
   n.scale.x*=.70 if i==0 else 1.16;n.scale.z*=.78 if i==0 else 1.14
 _redraw()
func _begin(n:String,p:Vector2,by_key:bool):
 if n.is_empty() or locked or not _available(n):return
 focus=controls.find(n)
 if n=="MA_Record" and not can_confirm():
  if tactility_chorus:focus=controls.find("MA_Fader");_hint("Move the chorus slider, then release it.")
  else:_hint("First complete the physical experiment, then operate its record contact.")
  return
 active=n;keyboard=by_key;start=p;start_world=nodes[n].global_position;dragged=false;destination=maxi(0,selected);initial_gain=gain
 if n in ["MA_Record","MA_Play"]:nodes[n].position.y-=.05
 _redraw()
func _move(p:Vector2):
 if active.is_empty() or active in ["MA_Record","MA_Play"]:return
 if p.distance_to(start)>7.:dragged=true
 if active=="MA_Fader":
  var a=drop_point(0);var b=drop_point(1);var d=b-a
  _set_gain((p-a).dot(d)/maxf(.01,d.length_squared()));return
 if active!="MA_Overlay":
  var idx=_nearest_dest(p)
  if idx>=0:destination=idx
 var ray=camera.project_ray_origin(p/size*Vector2(vp.size));var dir=camera.project_ray_normal(p/size*Vector2(vp.size))
 var y=start_world.y+.19;var t=(y-ray.y)/dir.y if absf(dir.y)>.001 else 0.
 nodes[active].global_position=ray+dir*t
 if mode=="threshold":_cable()
 _redraw()
func _cancel():
 if not active.is_empty():
  nodes[active].global_position=start_world
  if active=="MA_Fader":_set_gain(initial_gain)
  if mode=="threshold":_cable()
 active="";keyboard=false;dragged=false;_redraw()
func _commit():
 if not can_confirm() or locked:return
 locked=true;active="";_redraw()
 var valid=gain<=.25 if mode=="assembly" else selected==0 if mode=="approach" else selected==1
 var action="memetic_commit" if valid else "memetic_wrong"
 if low_motion:operated.emit(action)
 else:
  # Local preview motion precedes the native action; cancel/wrong never
  # commits a receipt. Persistent world transformation remains in State.
  var tw=create_tween()
  if valid and mode=="approach":tw.tween_property(nodes.MA_Overlay,"position:y",nodes.MA_Overlay.position.y+.18,.30)
  elif valid and mode=="interior":tw.tween_property(nodes.MA_Membrane1,"scale:x",nodes.MA_Membrane1.scale.x*1.12,.30)
  else:tw.tween_interval(.30)
  tw.parallel().tween_method(func(_v):_redraw(),0.,1.,.30)
  tw.tween_callback(func():operated.emit(action))
func _release(p:Vector2,by_key:bool):
 if active.is_empty():return
 var n=active
 if n in ["MA_Record","MA_Play"]:
  nodes[n].global_position=start_world;active="";keyboard=false;_redraw()
  if by_key or p.distance_to(start)<27:
   if n=="MA_Record":_commit()
   else:audition();_hint("Listen to the independent and collective signals.")
  return
 if not dragged:_cancel();return
 if n=="MA_Fader":
  reference_ready=true;active="";keyboard=false;focus=controls.find("MA_Record");ready_changed.emit(true);_hint("The witness is clear. Press RECORD." if gain<=.25 else "The chorus still masks the witness. Lower the slider.");_redraw();return
 if n=="MA_Overlay":
  if not by_key and p.distance_to(drop_point(0))>67:_cancel();return
  nodes[n].global_position=drop_world(0);aligned=true;active="";keyboard=false;focus=controls.find("MA_Pin");_hint("The scratches match. Compare both distances with Theo’s road survey, then place the pin.");_redraw();return
 var idx=destination if by_key else _nearest_dest(p)
 if idx<0:_cancel();return
 nodes[n].global_position=drop_world(idx);selected=idx;active="";keyboard=false;focus=controls.find("MA_Record");ready_changed.emit(can_confirm())
 if mode=="threshold":_cable()
 _membrane_response(idx)
 var result="Press RECORD to keep this reading."
 match mode:
  "approach":result="The survey road continues at two miles." if idx==0 else "The zero-mile copy ends the road at this sign. Compare Theo's survey."
  "threshold":result="The battery gives an independent reading. Press RECORD." if idx==1 else "No reading: the municipal cutout is open. Check the independent battery."
  "interior":result="The alternative membrane widens and reveals a platform. Press RECORD." if idx==1 else "The predicted opening contracts. Pull the pin clear and try the other aperture."
 _hint(result);_redraw()
func _keyboard_move(delta:int):
 if active in ["MA_Record","MA_Play"]:return
 dragged=true
 if active=="MA_Fader":_set_gain(gain+float(delta)*.2);return
 if active=="MA_Overlay":nodes[active].global_position=drop_world(0)+Vector3(0,.2,0)
 else:
  destination=0 if delta<0 else 1;nodes[active].global_position=drop_world(destination)+Vector3(0,.2,0)
 if mode=="threshold":_cable()
 _redraw()
func recover_wrong(message:String):
 # Native rejection already returned, without a save or receipt. Keep draft
 # gain and mask rather than rebuilding or asking the player to start again.
 locked=false;active="";keyboard=false;focus=0
 _hint(message);grab_focus();_redraw()
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  if not keyboard:_move(e.position)
  if active.is_empty():
   var n=_nearest(e.position)
   if not n.is_empty() and controls.find(n)!=focus:focus=controls.find(n);_redraw_marker()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),e.position,false)
  elif not active.is_empty() and not keyboard:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),e.position,false)
  elif not active.is_empty() and not keyboard:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and not active.is_empty() and not keyboard:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if not active.is_empty():_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var d=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  if keyboard and not active.is_empty():_keyboard_move(d)
  elif active.is_empty():
   for i in range(controls.size()):
    focus=posmod(focus+d,controls.size())
    if _available(controls[focus]):break
   _redraw_marker()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active.is_empty():_begin(controls[focus],part_point(controls[focus]),true)
  elif keyboard:
   if not active in ["MA_Record","MA_Play"] and not dragged:_cancel()
   else:_release(drop_point(destination),true)
  accept_event()
