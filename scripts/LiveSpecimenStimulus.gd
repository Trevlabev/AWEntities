extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Physical observations for every authored Interstice profile. This surface
## owns only temporary gesture, geometry and timing. State alone owns species,
## specimen identity, the one-time discovery, bond, XP and save transaction.
signal completed
signal exit_requested
signal cue_changed(text:String)
signal contact(kind:String)
const MAP="res://data/interstice-physical-stimuli.json"
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
const LEGACY_MODELS=["memetic","patterned","astral"]
const POINT_OFFSETS={
 "ST_PadL":Vector3(0,.075,0),"ST_PadR":Vector3(0,.075,0),"ST_Quiet":Vector3(0,.18,0),"ST_Observe":Vector3(0,.18,0),"ST_Reflect":Vector3(0,.24,0),"ST_Carriage":Vector3(0,.18,0),"ST_Record":Vector3(0,.15,0),
 "SP_FrameA":Vector3(0,.63,0),"SP_FrameB":Vector3(0,.63,0),"SP_Chair":Vector3(0,.35,0),"SP_MarkA":Vector3(0,.13,0),"SP_MarkB":Vector3(0,.13,0),
 "SP_Lamp":Vector3(0,.11,.50),"SP_Dimmer":Vector3(0,.14,0),"SP_Reflect":Vector3(0,.52,0),"SP_Witness":Vector3(0,.12,0),
 "SP_Soil":Vector3(0,.15,0),"SP_Leaf":Vector3(0,.04,-.28),"SP_BranchA":Vector3(0,.04,0),"SP_BranchB":Vector3(0,.04,0),"SP_PrintA":Vector3(0,.02,0),"SP_PrintB":Vector3(0,.02,0),"SP_Bud":Vector3(0,.48,0),"SP_TrackBar":Vector3(0,.06,0),
 "SP_WeightA":Vector3(0,.15,0),"SP_WeightB":Vector3(0,.15,0),"SP_Counter":Vector3(0,.12,0),"SP_Anchor":Vector3(0,.16,0),"SP_PaperA":Vector3(0,.04,0),"SP_PaperB":Vector3(0,.04,0),"SP_PaperTop":Vector3(0,.03,.17),"SP_Trace0":Vector3(0,.025,0),"SP_Trace1":Vector3(0,.025,0),"SP_Trace2":Vector3(0,.025,0)
}
var config:Dictionary={}
var steps:Array=[]
var family=""
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var face:TextureRect
var marker:Control
var caption:Label
var nodes:Dictionary={}
var origins:Dictionary={}
var controls:Array=[]
var ready_model=false
var finished=false
var selected=0
var progress=0
var active=""
var keyboard=false
var tracing=false
var pointer_start=Vector2.ZERO
var pointer_end=Vector2.ZERO
var baseline:Transform3D
var value=0.0
var elapsed=0.0
var wait_duration=0.0
var waiting=false
var wait_node=""
var pose_step:Dictionary={}
var last_render=-1
var beam:Node3D
var beam_origin:Transform3D
var pen:Node3D
var pen_origin:Transform3D
var plot_previous:Vector3
var plot_valid=false
var light_source:SpotLight3D
var dimmed=false
var seated:Array=[]
static func all_profiles()->Dictionary:
 var data=JSON.parse_string(FileAccess.get_file_as_string(MAP))
 return data.get("specimens",{}) if data is Dictionary else {}
func configure(spec:String,profile:Dictionary,reduce:bool=false):
 config=all_profiles().get(spec,{}).duplicate(true)
 if config.get("profile","")!=profile.get("id",""):config={}
 steps=config.get("steps",[]);family=str(config.get("model",""));low_motion=reduce
## Field surveys use the same physical apparatus and gesture engine, but the
## host's native survey admission and filing transaction remain independent.
func configure_survey(capability:String,reduce:bool=false):
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/field-survey-physical-instruments.json"))
 config=data.get("capabilities",{}).get(capability,{}).duplicate(true) if data is Dictionary else {}
 steps=config.get("steps",[]);family=str(config.get("model",""));low_motion=reduce
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Physical specimen observation / "+family
 accessibility_description="Use the actual apparatus. Arrow keys select parts; Enter grips or presses. While holding, arrows move the part; Enter releases. Escape cancels or returns."
 if config.is_empty() or steps.is_empty():_fault("No physical stimulus has been assigned.");return
 vp=SubViewport.new();vp.name="LiveSpecimenViewport";vp.size=Vector2i(maxi(420,roundi(size.x*2.2)),maxi(280,roundi(size.y*2.2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#141e1d");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b1c5bb");env.ambient_light_energy=.59
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 var prefix="starter-" if LEGACY_MODELS.has(family) else "specimen-"
 rig=MATERIALS.load_model("res://assets/ritual-live/"+prefix+family+"-live.glb")
 if rig==null:_fault("The physical observation apparatus could not be opened.");return
 vp.add_child(rig);MATERIALS.apply(rig);PhysicalUI.place_stage(rig,vp)
 for step in steps:
  var k=str(step.part)
  if controls.has(k):continue
  var n=rig.find_child(k,true,false) as Node3D
  if n==null:_fault("A required physical component is unavailable: "+k);return
  controls.append(k);nodes[k]=n;origins[k]=n.transform
 for k in ["ST_Timer","SP_Beam","SP_Pen","SP_Lamp","SP_Dimmer","SP_WeightA","SP_WeightB","SP_Counter"]:
  if nodes.has(k):continue
  var n=rig.find_child(k,true,false) as Node3D
  if n!=null:nodes[k]=n;origins[k]=n.transform
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.60 if family in ["frame","weights","light"] else 3.32
 camera.position=Vector3(.22,7.2,6.3);camera.look_at(Vector3(0,.40,0),Vector3.UP);camera.current=true
 for spec in [[Vector3(-53,-32,0),1.02,Color("#ffe5bf")],[Vector3(-30,133,0),.50,Color("#b3d7d7")],[Vector3(-20,46,0),.30,Color("#d8bc95")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=spec[0];l.light_energy=spec[1];l.light_color=spec[2]
 if family=="weights" and nodes.has("SP_Beam"):
  beam=nodes.SP_Beam;beam_origin=beam.transform
  if str(config.get("action",""))=="ALIGN THE COUNTERWEIGHT":beam.rotation.z=.14
 if family=="paper" and nodes.has("SP_Pen"):
  pen=nodes.SP_Pen;pen_origin=pen.transform
 if family=="light" and nodes.has("SP_Lamp"):
  light_source=SpotLight3D.new();nodes.SP_Lamp.add_child(light_source);light_source.position=Vector3(0,.04,.67);light_source.rotation=Vector3(-.72,PI,0);light_source.light_color=Color("#ffdda2");light_source.light_energy=.65 if str(config.action)=="RESTORE THE LAMP" else 3.0;light_source.spot_range=3.5;light_source.spot_angle=36
 face=TextureRect.new();face.texture=vp.get_texture();face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;face.stretch_mode=TextureRect.STRETCH_SCALE;face.mouse_filter=Control.MOUSE_FILTER_IGNORE;face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(face)
 PhysicalUI.install_surface(face,self,vp)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 caption=Label.new();caption.position=Vector2(6,4);caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#e4d8ad"));caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;caption.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;caption.size=Vector2(size.x-12,18);add_child(caption)
 selected=controls.find(str(steps[0].part));ready_model=true;_caption();call_deferred("grab_focus");set_process(false)
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(8,25);l.size=Vector2(size.x-16,45);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
func _vec(v:Variant)->Vector3:
 return Vector3(float(v[0]),float(v[1]),float(v[2])) if v is Array and v.size()==3 else Vector3.ZERO
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func _point_world(k:String)->Vector3:
 var n:Node3D=nodes[k];var offset:Vector3=POINT_OFFSETS.get(k,Vector3(0,.075,0));return n.to_global(offset)
func part_point(k:String)->Vector2:return _screen(_point_world(k)) if nodes.has(k) else Vector2.ZERO
func target_point(k:String)->Vector2:
 if progress>=steps.size() or str(steps[progress].part)!=k:return part_point(k)
 return _screen(_point_world(k)+_vec(steps[progress].get("direction",[])))
func current_text()->String:
 if finished:return "Observation recorded."
 if waiting:return str(pose_step.text)+"  "+str(roundi(100.0*elapsed/maxf(wait_duration,.01)))+"%"
 return str(steps[progress].text) if progress<steps.size() else ""
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(marker):marker.queue_redraw()
func _caption():
 if not is_instance_valid(caption):return
 var k=active if not active.is_empty() else str(controls[clampi(selected,0,controls.size()-1)])
 caption.text=str(config.action)+" / "+str(mini(progress+1,steps.size()))+" OF "+str(steps.size())
 if waiting:caption.text="OBSERVING THE ACTUAL RESPONSE"
 if is_instance_valid(marker):marker.queue_redraw()
func _draw_marker():
 if not ready_model or finished or waiting or progress>=steps.size():return
 var k=str(steps[progress].part)
 var p=part_point(k)
 marker.draw_arc(p,14 if k.begins_with("ST_Node") or k.begins_with("SP_Trace") else 20,0,TAU,32,Color("#f3d59a"),1.6,true)
 var kind=str(steps[progress].kind)
 if kind=="drag":
  var dest=pointer_end if not active.is_empty() else target_point(k)
  PhysicalUI.arrow(marker,p,dest,Color("#a5e0c1"))
  PhysicalUI.tag(marker,dest+Vector2(0,11),"MOVE HERE",Color("#a5e0c1"))
 else:PhysicalUI.tag(marker,p+Vector2(0,14),"TRACE" if kind=="trace" else "PRESS & OBSERVE" if kind=="hold" else "PRESS",Color("#a5e0c1"))
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for k in controls:
  var d=PhysicalUI.hit_score(nodes[k],camera,vp,size,p,part_point(k))
  if _expected(k) and d<INF:d*=.75
  if d<dist:dist=d;best=k
 return best
func _expected(k:String)->bool:return not finished and not waiting and progress<steps.size() and str(steps[progress].part)==k
func _press(k:String,pose:String,on:bool):
 var n:Node3D=nodes[k];n.transform=baseline
 if on:
  if pose=="press":n.position.y-=.045
  elif pose=="toggle":n.rotate_x(.55)
 _redraw()
func _apply(step:Dictionary,v:float):
 value=clampf(v,0,1);var n:Node3D=nodes[str(step.part)];n.transform=baseline
 if step.has("rotation_axis"):
  var a=float(step.angle)*value
  match str(step.rotation_axis):
   "x":n.rotate_x(a)
   "y":n.rotate_y(a)
   "z":n.rotate_z(a)
 else:n.position+=_vec(step.get("delta",[]))*value
 if family=="light" and str(step.part)=="SP_Dimmer" and is_instance_valid(light_source):
  light_source.light_energy=lerpf(.65,3.0,value) if str(config.action)=="RESTORE THE LAMP" else lerpf(3.0,.65,value)
 _redraw()
func _trace(k:String):
 var pos=_point_world(k)
 if family=="paper" and is_instance_valid(pen):
  pen.global_position=pos+Vector3(0,.015,0)
  if plot_valid and plot_previous.distance_to(pos)>.01:
   var mesh=CylinderMesh.new();mesh.top_radius=.008;mesh.bottom_radius=.008;mesh.height=plot_previous.distance_to(pos);mesh.radial_segments=6
   var ink=StandardMaterial3D.new();ink.albedo_color=Color("#252b2c");ink.roughness=.9;mesh.material=ink
   var line=MeshInstance3D.new();line.mesh=mesh;rig.add_child(line);line.global_position=(plot_previous+pos)*.5+Vector3(0,.012,0)
   var dir=(pos-plot_previous).normalized();line.basis=Basis.looking_at(dir,Vector3.UP)*Basis(Vector3.RIGHT,PI*.5)
  plot_previous=pos;plot_valid=true
 _redraw()
func _completed_part(k:String):
 if family!="weights" or not is_instance_valid(beam):return
 if k in ["SP_WeightA","SP_WeightB"] and not seated.has(k):seated.append(k)
 beam.transform=beam_origin
 if seated.size()==1:beam.rotate_z(.13 if seated[0]=="SP_WeightA" else -.13)
 if k=="SP_Counter":beam.transform=beam_origin
func _advance():
 if progress>=steps.size() or finished:return
 _completed_part(str(steps[progress].part));progress+=1;waiting=false;active="";keyboard=false;value=0.0;set_process(false)
 if progress>=steps.size():
  finished=true;_redraw();completed.emit();return
 selected=controls.find(str(steps[progress].part));cue_changed.emit(current_text());_caption()
func _begin(k:String,p:Vector2,with_key:bool):
 if waiting or finished or k.is_empty():return
 selected=controls.find(k)
 if not _expected(k):cue_changed.emit("Observe the indicated physical component first. "+current_text());_caption();return
 pose_step=steps[progress]
 if str(pose_step.kind)=="trace":
  tracing=true;_trace(k);contact.emit("trace");_advance();return
 active=k;keyboard=with_key;baseline=nodes[k].transform;value=0.0;pointer_start=part_point(k) if with_key else p;pointer_end=target_point(k)+(pointer_start-part_point(k))
 if str(pose_step.kind) in ["tap","hold"]:_press(k,str(pose_step.get("pose","press")),true)
 _caption()
func _move(p:Vector2):
 if tracing and not waiting and not finished and progress<steps.size() and str(steps[progress].kind)=="trace":
  var k=_nearest(p)
  if _expected(k):_trace(k);contact.emit("trace");_advance()
  return
 if active.is_empty() or waiting or str(pose_step.get("kind",""))!="drag":return
 var delta=pointer_end-pointer_start;_apply(pose_step,(p-pointer_start).dot(delta)/maxf(.01,delta.length_squared()))
func _finish(p:Vector2,with_key:bool):
 tracing=false
 if active.is_empty() or waiting or finished:return
 var k=active;var action=str(pose_step.kind)
 if action=="drag":
  if value<.70:nodes[k].transform=baseline;active="";keyboard=false;cue_changed.emit("Move the physical part farther along its travel. "+current_text());_caption();return
  _apply(pose_step,1.0);contact.emit("drag");_advance();return
 if not with_key and p.distance_to(part_point(k))>33:
  nodes[k].transform=baseline;active="";keyboard=false;_caption();return
 if action=="hold":
  contact.emit("hold");wait_node=k;waiting=true;wait_duration=float(pose_step.get("duration",1.8));elapsed=0.0;last_render=-1;active="";keyboard=false;set_process(true);cue_changed.emit(current_text());_caption();return
 if str(pose_step.get("pose","press"))!="toggle":nodes[k].transform=baseline
 contact.emit("tap:"+k);_advance()
func _process(delta:float):
 if not waiting:return
 elapsed=minf(wait_duration,elapsed+delta)
 var tick=roundi(10*elapsed)
 if tick!=last_render:
  last_render=tick
  if nodes.has("ST_Timer") and not low_motion:
   var timer:Node3D=nodes.ST_Timer;timer.transform=origins.ST_Timer;timer.rotate_y(-TAU*.70*elapsed/maxf(.01,wait_duration));_redraw()
  cue_changed.emit(current_text())
 if elapsed>=wait_duration:
  if nodes.has(wait_node) and str(pose_step.get("pose","press"))!="toggle":nodes[wait_node].transform=baseline
  _advance()
func _cancel():
 if waiting:
  if nodes.has(wait_node):nodes[wait_node].transform=baseline
  if nodes.has("ST_Timer"):nodes.ST_Timer.transform=origins.ST_Timer
  waiting=false;elapsed=0;wait_node="";set_process(false);cue_changed.emit(current_text());_caption();return
 if not active.is_empty():nodes[active].transform=baseline;active="";keyboard=false;value=0;_caption();return
 if tracing:tracing=false;return
 exit_requested.emit()
func _gui_input(e:InputEvent):
 if not ready_model or finished:return
 if e is InputEventMouseMotion:
  if not keyboard:_move(e.position)
  var k=_nearest(e.position)
  if not k.is_empty() and active.is_empty() and not waiting:selected=controls.find(k);_caption()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),e.position,false)
  else:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),e.position,false)
  else:_move(e.position);_finish(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):_cancel();accept_event();return
 if waiting:accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  if active.is_empty():
   var k=str(controls[selected]);_begin(k,part_point(k),true)
   if str(pose_step.get("kind",""))=="trace":tracing=false
  else:_finish(part_point(active),true)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var dir=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active.is_empty():selected=posmod(selected+dir,controls.size())
  elif keyboard and str(pose_step.get("kind",""))=="drag":_apply(pose_step,value+dir*.25)
  _caption();accept_event()
