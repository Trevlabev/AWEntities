extends Control
const PhysicalUI=preload("res://scripts/RitualPhysicalUI.gd")
## Actual modeled Compatibility Lab apparatus. State.StarterExperiment owns
## every receipt; this surface only translates physical operations to the
## existing transient input contract. No party/research or save writes here.
signal chosen(mode:String)
signal operated(action:String)
signal exit_requested
signal cue(text:String)
const IDS={"AWE-001":"memetic","AWE-004":"patterned","AWE-007":"astral"}
const NODES={
 "memetic":["ST_PadL","ST_PadR","ST_Quiet","ST_Observe","ST_Timer","ST_Indicator0","ST_Indicator1","ST_Indicator2"],
 "patterned":["ST_Node0","ST_Node1","ST_Node2","ST_Node3","ST_Node4","ST_Quiet","ST_Timer"],
 "astral":["ST_Reflect","ST_Carriage","ST_Record"]
}
const DESC={
 "ST_PadL":"Left physical resonator diaphragm", "ST_PadR":"Right physical resonator diaphragm",
 "ST_Quiet":"Quiet isolation paddle", "ST_Observe":"Independent quiet observation",
 "ST_Timer":"Independent stillness spindle", "ST_Reflect":"Rotating reflector with eight detents",
 "ST_Carriage":"Observer carriage on the optical track", "ST_Record":"Independent optical test contact",
 "ST_Node0":"First etched spiral contact", "ST_Node1":"Second etched spiral contact", "ST_Node2":"Third etched spiral contact", "ST_Node3":"Fourth etched spiral contact", "ST_Node4":"Fifth etched spiral contact"
}
var species=""
var family=""
var mode=""
var trial:Dictionary={}
var reduced=false
var nodes:Dictionary={}
var origins:Dictionary={}
var available:Array=[]
var surface:TextureRect
var marker:Control
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var caption:Label
var ready_model=false
var selected=0
var active=""
var keyboard=false
var pressed_node=""
var last_trace=""
var last_angle=0.0
var angle_ready=false
var rotation_accum=0.0
var input_clock=0.0
var active_feedback=""
var lights:Dictionary={}
var lens_materials:Dictionary={}
var pulse_side=""
var completed=false
func configure(id:String,choice:String,model:Dictionary,reduce:bool):
 species=id;family=IDS.get(id,"");mode=choice;trial=model.duplicate(true);reduced=reduce
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=Control.FOCUS_ALL
 accessibility_name="Physical "+family.capitalize()+" compatibility apparatus"
 accessibility_description="Select actual instrument components with arrows; Enter presses them. For reflector and carriage, Enter grabs, arrows move, Enter releases. Escape returns without recording."
 if family.is_empty():_fault("No compatibility apparatus assigned.");return
 vp=SubViewport.new();vp.name="PhysicalStarterViewport";vp.size=Vector2i(maxi(420,roundi(size.x*2.2)),maxi(280,roundi(size.y*2.2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#141b19");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b6b9aa");env.ambient_light_energy=.58
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=preload("res://scripts/LiveObjectMaterials.gd").load_model("res://assets/ritual-live/starter-"+family+"-live.glb")
 if rig==null:_fault("The physical compatibility apparatus could not be opened.");return
 vp.add_child(rig);preload("res://scripts/LiveObjectMaterials.gd").apply(rig);PhysicalUI.place_stage(rig,vp)
 for key in NODES[family]:
  var n=rig.find_child(key,true,false) as Node3D
  if n==null:_fault("A required instrument component is unavailable: "+key);return
  nodes[key]=n;origins[key]=n.transform
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.42
 camera.position=Vector3(.18,7.4,6.8);camera.look_at(Vector3(0,.33,0),Vector3.UP);camera.current=true
 for spec in [[Vector3(-54,-32,0),1.02,Color("#ffe3b8")],[Vector3(-28,130,0),.52,Color("#b3d9df")],[Vector3(-21,46,0),.33,Color("#e5c28b")]]:
  var light=DirectionalLight3D.new();vp.add_child(light);light.rotation_degrees=spec[0];light.light_energy=spec[1];light.light_color=spec[2]
 surface=TextureRect.new();surface.texture=vp.get_texture();surface.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;surface.stretch_mode=TextureRect.STRETCH_SCALE;surface.mouse_filter=Control.MOUSE_FILTER_IGNORE;surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(surface)
 PhysicalUI.install_surface(surface,self,vp)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 caption=Label.new();caption.position=Vector2(6,4);caption.add_theme_font_size_override("font_size",10);caption.add_theme_color_override("font_color",Color("#e9d4a7"));caption.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(caption)
 available=_available();ready_model=true
 for key in nodes:
  if key.begins_with("ST_Indicator") or key.begins_with("ST_Node") or key in ["ST_PadL","ST_PadR"]:
   _cache_light(key)
 update_model(trial)
 _caption();call_deferred("grab_focus")
 set_process(family=="memetic" and mode=="echo" and not reduced)
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(9,30);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;l.size=Vector2(size.x-18,55);add_child(l)
func _available()->Array:
 if mode.is_empty():
  match family:
   "memetic":return ["ST_Quiet","ST_Observe","ST_PadL","ST_PadR"]
   "patterned":return ["ST_Quiet","ST_Timer","ST_Node0","ST_Node1","ST_Node2","ST_Node3","ST_Node4"]
   "astral":return ["ST_Reflect","ST_Carriage"]
 match mode:
  "echo":return ["ST_PadL","ST_PadR"]
  "trace":return ["ST_Node0","ST_Node1","ST_Node2","ST_Node3","ST_Node4"]
  "reflect":return ["ST_Reflect","ST_Record"]
  "angle":return ["ST_Carriage","ST_Record"]
 return []
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func part_point(name:String)->Vector2:
 if not nodes.has(name) or not is_instance_valid(camera):return Vector2.ZERO
 var n:Node3D=nodes[name]
 var lift=.075
 if name in ["ST_Quiet","ST_Observe"]:lift=.18
 elif name=="ST_Reflect":lift=.24
 elif name=="ST_Carriage":lift=.18
 elif name=="ST_Record":lift=.15
 return _screen(n.global_position+Vector3(0,lift,0))
func reflector_center()->Vector2:return _screen(nodes.ST_Reflect.global_position+Vector3(0,.15,0))
func rail_point(i:int)->Vector2:return _screen(Vector3(.40+clampi(i,0,2)*.72,.78,-.08))
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(marker):marker.queue_redraw()
func _draw_marker():
 if not ready_model or completed or available.is_empty():return
 if not has_focus() and active.is_empty():return
 var k=str(available[clampi(selected,0,available.size()-1)])
 var p=part_point(k);var radius=18.0 if k in ["ST_Reflect","ST_Carriage"] else 12.0
 marker.draw_arc(p,radius,0,TAU,32,Color("#f3d59a"),1.5,true)
 if mode=="trace":
  for j in range(5):
   var q=part_point("ST_Node"+str(j))
   PhysicalUI.tag(marker,q+Vector2(0,10),str(j+1),Color("#a5e0c1"))
 elif mode=="angle":
  for j in range(3):
   var q=rail_point(j)
   marker.draw_arc(q,6,0,TAU,24,Color("#a5e0c1"),1.5,true)
 elif mode=="reflect":
  var q=reflector_center()
  marker.draw_arc(q,26,-PI*.8,PI*.8,40,Color("#a5e0c1"),1.3,true)
  PhysicalUI.arrow(marker,q+Vector2(13,-23),q+Vector2(27,-7),Color("#a5e0c1"))
 elif mode=="echo":
  PhysicalUI.tag(marker,part_point("ST_PadL")+Vector2(0,15),"LEFT",Color("#a5e0c1"))
  PhysicalUI.tag(marker,part_point("ST_PadR")+Vector2(0,15),"RIGHT",Color("#a5e0c1"))
func _caption():
 if not is_instance_valid(caption):return
 caption.text="OBSERVE WITHOUT DISTURBING THE INSTRUMENT" if available.is_empty() else str(DESC.get(available[clampi(selected,0,available.size()-1)],"Physical component")).to_upper()
 _redraw()
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for k in available:
  var radius=42.0 if k=="ST_Reflect" else 28.0 if k=="ST_Carriage" else 24.0 if k in ["ST_PadL","ST_PadR"] else 15.0
  var d=minf(PhysicalUI.hit_score(nodes[k],camera,vp,size,p,part_point(str(k))),p.distance_to(part_point(str(k))) if p.distance_to(part_point(str(k)))<=radius else INF)
  if d<dist:best=str(k);dist=d
 return best
func _cache_light(key:String):
 var rows=[]
 for n in nodes[key].find_children("*","MeshInstance3D",true,false):
  var name=str(n.name).to_lower()
  if not (name.contains("glass") or name.contains("lens") or name.contains("diaphragm")):continue
  for i in range(n.mesh.get_surface_count()):
   var original=n.get_active_material(i)
   if original is StandardMaterial3D:
    var live=original.duplicate() as StandardMaterial3D
    live.emission_enabled=true
    live.emission_energy_multiplier=original.emission_energy_multiplier if original.emission_enabled else 0.
    n.set_surface_override_material(i,live);rows.append([n,i,original,live])
 lights[key]=rows
func _glow(key:String,on:bool):
 if not lights.has(key) or lens_materials.get(key,null)==on:return
 lens_materials[key]=on
 for r in lights[key]:
  var original=r[2] as StandardMaterial3D;var mat=r[3] as StandardMaterial3D
  mat.albedo_color=original.albedo_color.lerp(Color("#d3b357"),.48) if on else original.albedo_color
  mat.emission=Color("#b17a31") if on else original.emission
  mat.emission_energy_multiplier=.7 if on else original.emission_energy_multiplier if original.emission_enabled else 0.
 _redraw()
func _press_pose(key:String,on:bool):
 if not nodes.has(key):return
 var n:Node3D=nodes[key];n.transform=origins[key]
 if on:n.position.y-=.05
 _redraw()
func update_model(model:Dictionary):
 trial=model.duplicate(true)
 if not ready_model:return
 if mode=="echo":
  for i in range(3):_glow("ST_Indicator"+str(i),i<int(trial.get("progress",0)))
 elif mode=="trace":
  for i in range(5):_glow("ST_Node"+str(i),i<int(trial.get("progress",0)))
 elif mode=="reflect":
  var n:Node3D=nodes.ST_Reflect;n.transform=origins.ST_Reflect;n.rotation.y-=float(trial.get("index",0))*PI/4.0
 elif mode=="angle":
  var n:Node3D=nodes.ST_Carriage;n.transform=origins.ST_Carriage;n.position.x+=float(trial.get("index",0))*.72
 elif mode in ["listen","wait"] and nodes.has("ST_Timer"):
  var n:Node3D=nodes.ST_Timer;n.transform=origins.ST_Timer;n.rotation.y=clampf(float(trial.get("elapsed",0))/2.4,0,1)*(-PI*.72 if family=="memetic" else -TAU*.75)
  if nodes.has("ST_Quiet"):
   var lever:Node3D=nodes.ST_Quiet;lever.transform=origins.ST_Quiet;lever.rotation.x=.45
 _redraw()
func _process(delta):
 if mode!="echo" or completed:return
 # Show the returning rhythm through the actual diaphragms. Explicit text in
 # the main readout preserves equivalent nonvisual and reduced-motion access.
 input_clock=fmod(input_clock+delta,3.6)
 var phase=int(input_clock/.65)
 var side="ST_PadR" if phase in [0,2] else "ST_PadL" if phase==1 else ""
 if side!=pulse_side:
  pulse_side=side
  for key in ["ST_PadL","ST_PadR"]:_glow(key,key==side)
func _choose(key:String):
 var path=""
 match family:
  "memetic":path="listen" if key in ["ST_Quiet","ST_Observe"] else "echo"
  "patterned":path="wait" if key in ["ST_Quiet","ST_Timer"] else "trace"
  "astral":path="reflect" if key=="ST_Reflect" else "angle"
 if not path.is_empty():
  completed=true;chosen.emit(path)
func _activate(key:String):
 if completed or not available.has(key):return
 if mode.is_empty():_choose(key);return
 match mode:
  "echo":operated.emit("tap_left" if key=="ST_PadL" else "tap_right")
  "trace":operated.emit("node_"+key.trim_prefix("ST_Node"))
  "reflect","angle":
   if key=="ST_Record":operated.emit("align" if mode=="reflect" else "inspect")
func _start_move(k:String,p:Vector2,key_input:bool):
 active=k;keyboard=key_input;rotation_accum=0;angle_ready=p.distance_to(reflector_center())>10 if k=="ST_Reflect" else false;last_angle=(p-reflector_center()).angle() if k=="ST_Reflect" else 0
 _caption()
func _move(p:Vector2):
 if active=="ST_Reflect":
  var angle=(p-reflector_center()).angle()
  if p.distance_to(reflector_center())<=10:return
  if not angle_ready:last_angle=angle;angle_ready=true;return
  rotation_accum+=wrapf(angle-last_angle,-PI,PI);last_angle=angle
  var step=PI/4.0
  # Native state remains the authority for every physical detent.
  while absf(rotation_accum)>=step and not completed:
   var dir=1 if rotation_accum>0 else -1
   rotation_accum-=dir*step
   operated.emit("rotate_right" if dir>0 else "rotate_left")
 elif active=="ST_Carriage":
  var a=rail_point(0);var z=rail_point(2)-a
  var fraction=clampf((p-a).dot(z)/maxf(z.length_squared(),.01),0,1)
  var wanted=roundi(fraction*2)
  var i=int(trial.get("index",0))
  if i!=wanted:
   var dir=1 if wanted>i else -1
   for step in range(absi(wanted-i)):operated.emit("step_right" if dir>0 else "step_left")
func _begin(p:Vector2):
 var k=_nearest(p)
 if k.is_empty():return
 selected=available.find(k);grab_focus()
 if mode=="trace":
  active="trace";last_trace=k;_press_pose(k,true);_activate(k);return
 if mode=="reflect" and k=="ST_Reflect" or mode=="angle" and k=="ST_Carriage":
  _start_move(k,p,false);return
 pressed_node=k;_press_pose(k,true);_caption()
func _end(p:Vector2):
 if active=="trace":
  if not last_trace.is_empty():_press_pose(last_trace,false)
  active="";last_trace="";_redraw();return
 if active in ["ST_Reflect","ST_Carriage"]:
  _move(p);active="";keyboard=false;_caption();return
 if not pressed_node.is_empty():
  var k=pressed_node;pressed_node="";_press_pose(k,false)
  if _nearest(p)==k:_activate(k)
func _drag(p:Vector2):
 if active=="trace":
  var k=_nearest(p)
  if not k.is_empty() and k!=last_trace:
   if not last_trace.is_empty():_press_pose(last_trace,false)
   last_trace=k;selected=available.find(k);_press_pose(k,true);_activate(k)
 elif active in ["ST_Reflect","ST_Carriage"] and not keyboard:_move(p)
 elif active.is_empty() and pressed_node.is_empty():
  var k=_nearest(p)
  if not k.is_empty():selected=available.find(k);_caption()
func _gui_input(e:InputEvent):
 if not ready_model or completed:return
 if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_B):
  if not active.is_empty():
   if active=="trace" and not last_trace.is_empty():_press_pose(last_trace,false)
   active="";last_trace="";keyboard=false;_caption()
  else:exit_requested.emit()
  accept_event();return
 if available.is_empty():return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:_begin(e.position)
  else:_end(e.position)
  accept_event();return
 if e is InputEventMouseMotion:_drag(e.position);accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(e.position)
  else:_end(e.position)
  accept_event();return
 if e is InputEventScreenDrag:_drag(e.position);accept_event();return
 if e.is_action_pressed("ui_accept") or (e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_A):
  var k=str(available[selected])
  if active in ["ST_Reflect","ST_Carriage"]:active="";keyboard=false;_caption()
  elif mode=="reflect" and k=="ST_Reflect" or mode=="angle" and k=="ST_Carriage":_start_move(k,part_point(k),true)
  else:_activate(k)
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var dir=1 if e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") else -1
  if active=="ST_Reflect":operated.emit("rotate_right" if dir>0 else "rotate_left")
  elif active=="ST_Carriage":operated.emit("step_right" if dir>0 else "step_left")
  else:selected=posmod(selected+dir,available.size());_caption()
  accept_event()
