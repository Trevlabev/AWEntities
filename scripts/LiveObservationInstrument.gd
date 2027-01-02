extends Control
## Live Directorate reader and room-eight receiver. Local manipulations have
## no case authority; only admitted native action signals are emitted.
signal operated(action:String)
signal exit_requested
signal readout(text:String)
var mode=""
var powered=false
var enabled=false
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
var initial_value=0.0
var keyboard=false
var start=Vector2.ZERO
var finish=Vector2.ZERO
var placed=false
var lens_value=0.5
var seen:Array=[]
var elapsed=0.0
var power_surfaces:Array=[]
var tactility_receiver=false
var trace_bars:Array[Node3D]=[]
var trace_targets:Array[float]=[1.0,14.3089,16.1792,7.6085,1.9667,1.4693,7.2694,6.3716,6.5454,18.0171,18.112,6.1295,8.4217,10.7598,4.55,1.193,5.9303,13.632,12.4332,2.1537,15.6879,18.0195,8.6802,3.1452,3.8858,3.6156,4.412,6.4676,17.1119,17.4265,5.3152,10.4015,13.8944,7.2009,1.119,3.7007,10.5078]
var last_clock_fraction=-1.0
var trace_fraction=-1.0
const RECONSTRUCTED_RECEIVER="res://assets/ritual-live/tactility-room08-live.glb"
const LABELS={
 "badge":["Maren's credential • lift and carry","Independent tray record contact • press"],
 "observe":["Independent optical carriage • slide","Witness record contact • press","Reader power contact • disconnect"],
 "panel":["Calibration record contact","Reader power contact • press"],
 "resolve":["Independent isolation connector • pull","Reader power contact • retreat"],
 "receiver":["Mechanical stopwatch • start silence","Dictation microphone • say test phrase"],
 "silence":["Stopwatch • leave the room undisturbed","Microphone • disconnected"]
}
func configure(m:String,p:bool=false,e:bool=true,low:bool=false):
 mode=m;powered=p;enabled=e;low_motion=low
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Physical "+mode+" observation"
 accessibility_description="Arrow keys select the modeled components, Enter begins movement or presses the contact, arrows manipulate, Enter releases. Escape cancels or steps back."
 vp=SubViewport.new();vp.name="ObservationViewport";vp.size=Vector2i(maxi(400,roundi(size.x*2.2)),maxi(300,roundi(size.y*2.2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#151a1a" if mode in ["panel","badge","observe"] else "#1b1817");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b9b7aa");env.ambient_light_energy=.55
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var model_name="receiver" if mode in ["receiver","silence"] else "directorate"
 if model_name=="receiver":
  rig=preload("res://scripts/LiveObjectMaterials.gd").load_model(RECONSTRUCTED_RECEIVER)
  if rig!=null:
   tactility_receiver=rig.find_child("TV_Stopwatch",true,false)!=null and rig.find_child("TV_Microphone",true,false)!=null and rig.find_child("TV_SecondHand",true,false)!=null
   if tactility_receiver:
    for i in range(trace_targets.size()):
     var name="Trace" if i==0 else "Trace_%03d"%i
     var bar=rig.find_child(name,true,false) as Node3D
     if bar==null:tactility_receiver=false;break
     trace_bars.append(bar)
   if not tactility_receiver:trace_bars.clear();rig.free();rig=null
 if rig==null:rig=preload("res://scripts/LiveObjectMaterials.gd").load_model("res://assets/ritual-live/"+model_name+"-observation-live.glb")
 if rig==null:_fault("The physical observation instrument could not be opened.");return
 vp.add_child(rig)
 if tactility_receiver:
  for a in rig.find_children("*","AnimationPlayer",true,false):a.stop()
  for bar in trace_bars:bar.scale=Vector3.ONE
  trace_fraction=0.0
 else:preload("res://scripts/LiveObjectMaterials.gd").apply(rig)
 var names={"badge":["ORD_Card","ORD_Record"],"observe":["ORD_Lens","ORD_Record","ORD_Power"],"resolve":["ORD_Isolation","ORD_Power"],"panel":["ORD_Record","ORD_Power"],"receiver":["TV_Stopwatch","TV_Microphone"],"silence":["TV_Stopwatch","TV_Microphone"]}[mode]
 for n in names:
  var p=rig.find_child(n,true,false) as Node3D
  if p==null:_fault("A required physical component is unavailable.");return
  parts.append(p);origin.append(p.transform)
 var card=rig.find_child("ORD_Card",true,false) as Node3D
 if card!=null:
  if mode in ["observe","resolve"]:card.position.x+=2.15
  if mode=="panel":card.hide()
 var optics=rig.find_child("ORD_Lens",true,false) as Node3D
 if optics!=null and mode!="observe":optics.hide()
 var isolation=rig.find_child("ORD_Isolation",true,false) as Node3D
 if isolation!=null and mode!="resolve":isolation.hide()
 var record=rig.find_child("ORD_Record",true,false) as Node3D
 if record!=null and mode=="resolve":record.hide()
 if mode=="resolve":
  for n in rig.find_children("*","MeshInstance3D",true,false):
   if str(n.name).to_lower().contains("handoff_engraved_plate") or str(n.name).to_lower().contains("handoff engraved plate"):n.hide()
 if model_name=="directorate":
  for n in rig.find_children("*","MeshInstance3D",true,false):
   var name=str(n.name).to_lower()
   if not name.contains("illuminated_face") and not name.contains("illuminated face") and not name.contains("phosphor_contact") and not name.contains("phosphor contact"):continue
   for i in range(n.mesh.get_surface_count()):
    var src=n.get_active_material(i)
    if src is StandardMaterial3D:
     var live=src.duplicate() as StandardMaterial3D
     live.emission_enabled=true
     live.emission_energy_multiplier=src.emission_energy_multiplier if src.emission_enabled else 0.
     n.set_surface_override_material(i,live);power_surfaces.append([n,i,src,live])
  _reader_power(powered)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.95 if model_name=="directorate" else 3.70
 if tactility_receiver:
  camera.size=maxf(3.55,7.15/maxf(1.0,size.x/size.y));camera.position=Vector3(0,10,3.9);camera.look_at(Vector3(0,.28,0),Vector3.UP)
 else:
  camera.position=Vector3(.40,7.4,6.6);camera.look_at(Vector3(0,.98 if model_name=="directorate" else .62,0),Vector3.UP)
 camera.current=true
 for spec in [[Vector3(-53,-32,0),1.0,Color("#ffe1b5")],[Vector3(-32,137,0),.48,Color("#a2c8d8")],[Vector3(-20,48,0),.30,Color("#e5b57c")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=spec[0];l.light_energy=spec[1];l.light_color=spec[2]
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 witness=Control.new();witness.mouse_filter=Control.MOUSE_FILTER_IGNORE;witness.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(witness);witness.draw.connect(_draw_witness)
 caption=Label.new();caption.position=Vector2(6,4);caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.add_theme_font_size_override("font_size",9);caption.add_theme_color_override("font_color",Color("#f2ddb2"));add_child(caption)
 ready_model=true
 if mode=="panel":selection=1
 _caption();call_deferred("grab_focus")
func _reader_power(on:bool):
 for row in power_surfaces:
  var src=row[2] as StandardMaterial3D;var mat=row[3] as StandardMaterial3D
  mat.albedo_color=src.albedo_color if on else src.albedo_color*Color(.17,.18,.17,1)
  mat.emission_energy_multiplier=src.emission_energy_multiplier if on and src.emission_enabled else 0.
 _redraw()
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(10,45);add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func part_point(i:int)->Vector2:
 var p=parts[i].global_position
 if mode=="badge":
  return _screen(p+Vector3(0,.06 if i==0 else .12,0))
 if mode=="observe":
  return _screen(p+Vector3(0,.25 if i==0 else .12 if i==1 else 0,.055 if i==2 else 0))
 if mode=="panel":return _screen(p+Vector3(0,.12 if i==0 else 0,.055 if i==1 else 0))
 if mode=="resolve":return _screen(p+Vector3(0,.045 if i==0 else 0,.14 if i==0 else .055))
 if tactility_receiver:return _screen(p+Vector3(0,.12,0))
 if i==0:return _screen(p+Vector3(0,.10,0))
 return _screen(p+Vector3(0,.40,0))
func target_point(i:int)->Vector2:
 if mode=="badge" and i==0:return _screen(Vector3(1.03,1.17,.65))
 if mode=="resolve" and i==0:return _screen(parts[0].global_position+Vector3(0,.045,.69))
 return part_point(i)
func lens_point(i:int)->Vector2:return _screen(Vector3(-1.12 if i==0 else 1.12,1.47,.27))
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(witness):witness.queue_redraw()
func _draw_witness():
 if not ready_model or committed or mode=="silence":return
 var p=start if active>=0 else part_point(selection)
 if has_focus() or active>=0:witness.draw_arc(p,15,-PI*.95,PI*.95,36,Color("#d8b477"),1,true)
 if active>=0 and mode in ["badge","resolve"] and active==0:witness.draw_dashed_line(start,finish,Color("#cfbb8480"),1,5,true)
func _caption():
 if not is_instance_valid(caption):return
 caption.text=LABELS[mode][selection]
 if mode=="panel" and selection==1 and not enabled:caption.text+=" / LOCKED"
 if mode=="silence":caption.text="No voice. No power. An independent observation."
 elif tactility_receiver and committed:caption.text="REFERENCE ACCEPTED / WATCH THE SCREEN"
 _redraw()
func _nearest(p:Vector2)->int:
 var best=-1;var dist=INF
 for i in range(parts.size()):
  if mode=="panel" and i==0:continue
  if tactility_receiver:
   var score=preload("res://scripts/RitualPhysicalUI.gd").hit_score(parts[i],camera,vp,size,p,part_point(i))
   if score<dist:best=i;dist=score
   continue
  var d=p.distance_to(part_point(i))
  if d<dist and d<(42 if i==0 and mode in ["badge","observe","resolve"] else 27):best=i;dist=d
 return best
func _moveable(i:int)->bool:return i==0 and mode in ["badge","observe","resolve"]
func _begin(i:int,k:bool):
 if i<0 or committed or mode=="silence":return
 if mode=="panel" and i==0:return
 active=i;selection=i;keyboard=k
 initial_value=(1.0 if placed else 0.0) if mode=="badge" else lens_value if mode=="observe" else 0
 value=initial_value;start=part_point(i)
 finish=_screen(Vector3(-1.12,1.17,.65)) if mode=="badge" and placed else target_point(i)
 _caption()
func _pose(i:int,v:float):
 var p=parts[i];p.transform=origin[i]
 if i==0 and mode=="badge":p.position.x+=2.15*v;p.position.y+=.19*sin(PI*v)
 elif i==0 and mode=="observe":p.position.x+=lerpf(-1.12,1.12,v)
 elif i==0 and mode=="resolve":p.position.z+=.55*v
 elif mode in ["panel","observe","resolve"] and i==parts.size()-1:p.position.z-=.065*v
 else:p.position.y-=.045*v
 _redraw()
func _move(p:Vector2):
 if active<0 or not _moveable(active):return
 if mode=="badge":
  var d=finish-start;var progress=clampf((p-start).dot(d)/maxf(d.length_squared(),.01),0,1)
  value=1.0-progress if placed else progress
 elif mode=="observe":
  var a=lens_point(0);var d=lens_point(1)-a;value=clampf((p-a).dot(d)/maxf(d.length_squared(),.01),0,1)
 else:
  var d=finish-start;value=clampf((p-start).dot(d)/maxf(d.length_squared(),.01),0,1)
 _pose(active,value)
func _cancel():
 if active>=0:_pose(active,initial_value if _moveable(active) else 0)
 active=-1;keyboard=false;_caption()
func _remember_lens(v:float):
 if v<=.12 and not seen.has("maren"):seen.append("maren");readout.emit("MAREN / UNCHANGED. She has not moved.")
 if v>=.88 and not seen.has("badge"):seen.append("badge");readout.emit("TRAY / RESPONSE. The manifestation turns toward the badge.")
 if seen.size()==2:readout.emit("Both independent witnesses recorded. Press the physical record contact.")
func _release(p:Vector2,k:bool):
 if active<0:return
 var i=active
 if _moveable(i):
  if mode=="badge":
   value=1.0 if value>=.84 else 0.0 if value<=.16 else initial_value
   placed=value>.9;_pose(i,value);readout.emit("Credential seated, still Maren’s property. Press the record contact." if placed else "Credential remains with Maren.")
  elif mode=="observe":lens_value=value;_pose(i,value);_remember_lens(value)
  else:
   if value<.84 or (not k and p.distance_to(finish)>25):_cancel();return
   _pose(i,1);active=-1;keyboard=false;committed=true;_reader_power(false);_redraw()
   if low_motion:operated.emit("separate")
   else:
    var tween=create_tween();tween.tween_interval(.25);tween.tween_callback(func():operated.emit("separate"))
   return
  active=-1;keyboard=false;_caption();return
 if not k and p.distance_to(part_point(i))>24:_cancel();return
 var action=""
 if mode=="badge":
  if not placed:readout.emit("Move the consenting employee’s credential to the independent tray first.");_cancel();return
  action="separate_badge"
 elif mode=="observe":
  if i==2:action="retreat"
  elif seen.size()==2:action="observe"
  else:readout.emit("A single witness cannot establish the relation.");_cancel();return
 elif mode=="resolve":action="retreat"
 elif mode=="panel":
  if not enabled:readout.emit("The independent control, consent and return marker must be verified.");_cancel();return
  action="retreat" if powered else "test"
 elif mode=="receiver":action="silence" if i==0 else "phrase"
 if action.is_empty():_cancel();return
 _pose(i,1);committed=true;active=-1;keyboard=false
 if action=="test":_reader_power(true)
 elif action=="retreat":_reader_power(false)
 _redraw()
 if low_motion:operated.emit(action)
 else:
  var tw=create_tween();tw.tween_interval(.22);tw.tween_callback(func():operated.emit(action))
func set_silence_fraction(v:float):
 if mode!="silence" or not ready_model:return
 if tactility_receiver and absf(v-last_clock_fraction)<1.0/120.0 and v<1.0:return
 last_clock_fraction=v
 var hand=rig.find_child("TV_SecondHand",true,false) as Node3D
 if hand!=null:hand.rotation.y=-clampf(v,0,1)*TAU/6
 _redraw()
func show_accepted_observation():
 # Called only after the existing native test is successfully persisted.
 # Never write State or emit a second receipt from the trace.
 if not tactility_receiver:return
 committed=true
 if low_motion:_trace_pose(1.0)
 else:
  for i in range(1,9):
   if not is_inside_tree():return
   _trace_pose(float(i)/8.0)
   await get_tree().create_timer(.05).timeout
 _caption()
func _trace_pose(v:float):
 if not tactility_receiver:return
 trace_fraction=clampf(v,0,1)
 for i in range(trace_bars.size()):
  trace_bars[i].scale=Vector3(1,1,lerpf(1.0,trace_targets[i],trace_fraction))
 _redraw()
func _gui_input(e:InputEvent):
 if not ready_model or committed:return
 if e.is_action_pressed("ui_cancel"):
  if active>=0:_cancel()
  else:exit_requested.emit()
  accept_event();return
 if mode=="silence":return
 if e is InputEventMouseMotion:
  if active>=0 and not keyboard:_move(e.position)
  else:
   var i=_nearest(e.position);if i>=0:selection=i;_caption()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:
   grab_focus()
   var hit=_nearest(e.position)
   if hit<0 and tactility_receiver:
    selection=0;_caption();readout.emit("Unplugged. Use the stopwatch or microphone, not the television knobs.")
   else:_begin(hit,false)
  elif active>=0:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),false)
  else:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and active>=0:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active<0:_begin(selection,true)
  else:_release(finish,true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var dir=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active<0:selection=1 if mode=="panel" else posmod(selection+dir,parts.size())
  elif keyboard and _moveable(active):value=clampf(value+dir*.25,0,1);_pose(active,value)
  _caption();accept_event()
