extends Control
## Live three-dimensional DEAD AIR evidence handling. Only actual physical
## comparison, deposition, or isolation emits the existing native action.
signal operated(action:String)
signal draft_changed(order:Array)
signal cue_changed(text:String)
signal exit_requested
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
var kind=""
var stage_index=0
var phase="handle"
var low_motion=false
# Compatibility with existing AftervoiceAudition and native evidence receipts.
var order:Array=[0,2,1]
var callback_busy=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var view:TextureRect
var marker:Control
var nodes:Dictionary={}
var origins:Dictionary={}
var slot_positions:Array[Vector3]=[]
var controls:Array[String]=[]
var part=""
var focus_index=0
var destination=0
var from_index=-1
var active=false
var keyboard=false
var ready_model=false
var start=Vector2.ZERO
var last=Vector2.ZERO
var start_world=Vector3.ZERO
var drag_world=Vector3.ZERO
var dragged=false
var cable_segments:Array[MeshInstance3D]=[]
func configure(mode:String,index:int,reduce:bool=false,phase_name:String="handle"):
 kind=mode;stage_index=index;low_motion=reduce;phase=phase_name
func _ready():
 mouse_filter=MOUSE_FILTER_STOP;focus_mode=FOCUS_ALL
 accessibility_name="DEAD AIR / "+kind+" physical apparatus"
 accessibility_description="Select a physical component with arrows, press Enter to pick it up, choose a physical destination with arrows, then Enter to place. Escape cancels a grip or leaves."
 vp=SubViewport.new();vp.name="DeadAirApparatusViewport";vp.size=Vector2i(maxi(640,roundi(size.x*2)),maxi(300,roundi(size.y*2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#18201f");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b8c8be");env.ambient_light_energy=.56
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=MATERIALS.load_model("res://assets/ritual-live/dead-air-"+kind+"-live.glb")
 if rig==null:_fault("The physical apparatus could not be opened.");return
 vp.add_child(rig);MATERIALS.apply(rig)
 var names:Array=[]
 match kind:
  "woods":names=["MA_Echo0","MA_Echo1","MA_Echo2","MA_Compare","MA_Slot0","MA_Slot1","MA_Slot2"];controls.assign(names.slice(0,4))
  "studio":names=["MA_Phrase0","MA_Phrase1","MA_Microphone","MA_Record"];controls.assign(names.slice(0,2))
  "archive":names=["MA_Reel","MA_Sleeve","MA_Record"];controls.assign(["MA_Reel"])
  "chamber":names=["MA_Plug","MA_Socket0","MA_Socket1","MA_LeadAnchor","MA_Record"];controls.assign(["MA_Plug"])
 if phase in ["verify","attest"]:controls.assign(["MA_Record"])
 for name in names:
  var n=rig.find_child(name,true,false) as Node3D
  if n==null:_fault("The physical component is unavailable: "+name);return
  nodes[name]=n;origins[name]=n.transform
 if phase in ["verify","attest"] and kind=="archive":nodes.MA_Reel.global_position=nodes.MA_Sleeve.global_position+Vector3(0,.16,0)
 if phase in ["attest","sync"] and kind=="chamber":nodes.MA_Plug.global_position=nodes.MA_Socket1.global_position+Vector3(0,.17,0)
 if kind=="studio":_add_dark_witness_lamp()
 if kind=="woods":
  for i in range(3):slot_positions.append(nodes["MA_Echo"+str(i)].global_position)
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.82 if kind!="studio" else 3.10
 camera.position=Vector3(.20,7.5,6.5);camera.look_at(Vector3(0,.38,0),Vector3.UP);camera.current=true
 for s in [[Vector3(-52,-32,0),1.04,Color("#ffe4b5")],[Vector3(-32,132,0),.49,Color("#b2d7dc")],[Vector3(-22,45,0),.26,Color("#d3b58b")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=s[0];l.light_energy=s[1];l.light_color=s[2]
 view=TextureRect.new();view.texture=vp.get_texture();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_SCALE;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(view)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 if kind=="chamber":
  for i in range(5):
   var m=CylinderMesh.new();m.top_radius=.033;m.bottom_radius=.033;m.radial_segments=10
   var mat=StandardMaterial3D.new();mat.albedo_color=Color("#755b3e");mat.roughness=.88;m.material=mat
   var segment=MeshInstance3D.new();segment.mesh=m;rig.add_child(segment);cable_segments.append(segment)
  _cable()
 focus_entered.connect(_redraw_marker);focus_exited.connect(_redraw_marker)
 ready_model=true;_redraw();call_deferred("grab_focus")
# Reuse the authored work lamp geometry from the existing relation rig.
# No light source or emission: the independent physical lamp stays dark.
func _add_dark_witness_lamp():
 var library=MATERIALS.load_model("res://assets/ritual-live/lamp-relation-live.glb")
 if library==null:return
 var lamp=library.find_child("REL_Left",true,false) as Node3D
 if lamp==null:library.free();return
 lamp.owner=null
 for child in lamp.find_children("*","",true,false):child.owner=null
 lamp.get_parent().remove_child(lamp);rig.add_child(lamp);lamp.name="MA_DarkWitnessLamp"
 lamp.position=Vector3(.36,.28,-.82);lamp.scale=Vector3.ONE*.64;lamp.rotation_degrees=Vector3.ZERO
 MATERIALS.apply(lamp)
 var lens=lamp.find_child("Ivory work lamp lens",true,false) as MeshInstance3D
 if lens!=null:
  var off=StandardMaterial3D.new();off.albedo_color=Color("#595e58");off.roughness=.63;off.emission_enabled=false;lens.material_override=off
 nodes["MA_DarkWitnessLamp"]=lamp;library.free()
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(9,25);l.size=Vector2(size.x-18,45);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func _world_point(name:String)->Vector3:
 var n:Node3D=nodes[name]
 var offset=Vector3(0,.09,0)
 if name.begins_with("MA_Phrase"):offset=Vector3(0,.025,0)
 elif name=="MA_Microphone":offset=Vector3(0,.28,0)
 elif name=="MA_Reel":offset=Vector3(0,.2,0)
 elif name=="MA_Plug":offset=Vector3(0,.12,0)
 return n.to_global(offset)
func part_point(name:String)->Vector2:
 return _screen(_world_point(name)) if nodes.has(name) else Vector2.ZERO
func drop_world(index:int=0)->Vector3:
 match kind:
  "woods":return slot_positions[clampi(index,0,2)]
  "studio":return nodes.MA_Microphone.global_position+Vector3(0,-.74,.55)
  "archive":return nodes.MA_Sleeve.global_position+Vector3(0,.16,0)
  "chamber":return nodes["MA_Socket0" if phase=="sync" else "MA_Socket1"].global_position+Vector3(0,.17,0)
 return Vector3.ZERO
func drop_point(index:int=0)->Vector2:
 return _screen(drop_world(index)+Vector3(0,.10,0))
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for n in controls:
  var d=p.distance_to(part_point(n));var radius=34.0 if n=="MA_Compare" or n=="MA_Plug" else 46.0 if n.begins_with("MA_Echo") else 65.0
  if d<dist and d<radius:dist=d;best=n
 return best
func _nearest_slot(p:Vector2)->int:
 var i=-1;var d=INF
 for x in range(3):
  var v=p.distance_to(drop_point(x))
  if v<d and v<51.0:d=v;i=x
 return i
func _slot_of(name:String)->int:
 var n:Node3D=nodes[name];var best=0;var dist=INF
 for i in range(3):
  var d=n.global_position.distance_to(slot_positions[i])
  if d<dist:dist=d;best=i
 return best
# Caption the source/receipts alongside the physical apparatus. The source
# and draft remain independent even when audio is muted.
func _readout(anchor:Vector2,text:String,above:bool=true):
 var font=ThemeDB.fallback_font;var fs=9;var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+10.
 var pos=Vector2(clampf(anchor.x-width*.5,3,maxf(3,size.x-width-3)),clampf(anchor.y+(-26. if above else 15.),3,size.y-17.))
 var box=Rect2(pos,Vector2(width,15));marker.draw_rect(box,Color("#111b1ceb"));marker.draw_rect(box,Color("#8b9271"),false,.7)
 marker.draw_line(anchor,Vector2(clampf(anchor.x,pos.x,pos.x+width),pos.y+(15. if above else 0.)),Color("#b1a77c95"),.7,true)
 marker.draw_string(font,pos+Vector2(5,11),text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#e1d8b9"))
func _strip(text:String,pos:Vector2,tint:Color=Color("#e1d8b9")):
 marker.draw_string(ThemeDB.fallback_font,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,9,tint)
func _readings():
 match kind:
  "woods":
   _strip("LENA'S ORIGINAL: 1 · 2 · 3",Vector2(9,11))
   _strip("GROVE DRAFT: %s · %s · %s"%[order[0]+1,order[1]+1,order[2]+1],Vector2(9,size.y-8),Color("#ddd3b4"))
   for i in range(3):_readout(part_point("MA_Echo"+str(i)),"SYLLABLE %d"%[1,3,2][i],false)
  "studio":
   _strip("PRINTED BEFORE SPEECH: THE LAMP IS ON  |  LAMP: DARK",Vector2(9,11))
   _readout(part_point("MA_Microphone"),"MIC / UNPOWERED",true)
   if nodes.has("MA_DarkWitnessLamp"):_readout(part_point("MA_DarkWitnessLamp"),"DARK LAMP",false)
   if phase=="verify":_strip("NEW STATEMENT: THE LAMP STAYS DARK · ORIGINAL RETAINED",Vector2(9,size.y-8))
   else:
    _readout(part_point("MA_Phrase0"),"THE LAMP IS ON",false)
    _readout(part_point("MA_Phrase1"),"THE LAMP STAYS DARK",false)
  "archive":
   if phase=="attest":_strip("A: WAITED ON BRIDGE  |  B: WAITED ON RIDGE  |  BOTH RETAINED",Vector2(9,11))
   else:_strip("TAPE A: CROSSING FAILED / BRIDGE" if stage_index==0 else "TAPE B: CROSSING HELD / RIDGE",Vector2(9,11))
   _readout(part_point("MA_Sleeve"),"INDEPENDENT EVIDENCE SLEEVE",false)
   _strip("SAME VOICE AND TIMESTAMP. TWO DIFFERENT ACTIONS.",Vector2(9,size.y-8))
  "chamber":
   _readout(part_point("MA_Socket0"),"SHARED CLOCK",true)
   _readout(part_point("MA_Socket1"),"INDEPENDENT BATTERY",true)
   var y=size.y-13.;var synchronous=phase=="sync" and callback_busy
   _strip("LEFT",Vector2(9,y));_strip("RIGHT",Vector2(9,y+10))
   for i in [0,3,6]:marker.draw_rect(Rect2(42+i*11,y-7,5,7),Color("#cfb676"))
   for i in ([0,3,6] if synchronous else [1,3,5]):marker.draw_rect(Rect2(42+i*11,y+3,5,7),Color("#90c8a7"))
   _strip("LINKED / MATCHED" if synchronous else "SEPARATE TIMING",Vector2(137,y+5))
func _draw_marker():
 if not ready_model:return
 _readings()
 if callback_busy or not has_focus():return
 var name=part if active else controls[focus_index]
 var at=part_point(name);marker.draw_arc(at,16 if name=="MA_Plug" or name in ["MA_Compare","MA_Record"] else 21,-PI*.95,PI*.95,32,Color("#d7ba83"),1.0,true)
 if active and not name in ["MA_Compare","MA_Record"]:
  var to=drop_point(destination);marker.draw_arc(to,24,-PI,PI,32,Color("#7ab49e"),1.0,true)
  marker.draw_dashed_line(at,to,Color("#b7c3a095"),1.0,5.0,true)
func _redraw_marker():
 if is_instance_valid(marker):marker.queue_redraw()
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 _redraw_marker()
func _cable():
 if cable_segments.is_empty():return
 var a:Vector3=nodes.MA_LeadAnchor.global_position
 var b:Vector3=nodes.MA_Plug.global_position+Vector3(0,.13,0)
 var pts:Array[Vector3]=[a]
 for i in range(1,5):
  var t=float(i)/5.;var v=a.lerp(b,t);v.z+=.43*sin(t*PI);v.y=maxf(v.y,.53);pts.append(v)
 pts.append(b)
 for i in range(5):
  var seg=cable_segments[i];var d=pts[i+1]-pts[i];seg.mesh.height=maxf(.001,d.length());seg.global_position=(pts[i+1]+pts[i])*.5
  if d.length()>.001:seg.global_basis=Basis.looking_at(d.normalized(),Vector3.UP if absf(d.normalized().dot(Vector3.UP))<.97 else Vector3.RIGHT)*Basis(Vector3.RIGHT,PI*.5)
func _hint(t:String):
 cue_changed.emit(t);_redraw_marker()
func _begin(name:String,p:Vector2,via_keyboard:bool):
 if name.is_empty() or callback_busy:return
 part=name;focus_index=controls.find(name);active=true;keyboard=via_keyboard;start=p;last=p;dragged=false
 start_world=nodes[name].global_position;drag_world=start_world
 from_index=_slot_of(name) if kind=="woods" and not name in ["MA_Compare","MA_Record"] else -1
 destination=from_index if from_index>=0 else 0
 if name in ["MA_Compare","MA_Record"]:nodes[name].position.y-=.05
 _redraw()
func _move(p:Vector2):
 if not active or part in ["MA_Compare","MA_Record"]:return
 last=p
 var delta=p-start
 if delta.length()>7.:dragged=true
 if kind=="woods":
  var ix=_nearest_slot(p)
  if ix>=0:destination=ix
 var ray=camera.project_ray_origin(p/size*Vector2(vp.size))
 var dir=camera.project_ray_normal(p/size*Vector2(vp.size))
 var y=start_world.y+.18
 var t=(y-ray.y)/dir.y if absf(dir.y)>.001 else 0.
 drag_world=ray+dir*t
 nodes[part].global_position=drag_world
 if kind=="chamber":_cable()
 _redraw()
func _reset_grip():
 if active:
  nodes[part].global_position=start_world
  if kind=="chamber":_cable()
 active=false;keyboard=false;part="";from_index=-1;dragged=false;_redraw()
func _emit_action(action:String):
 if callback_busy:return
 callback_busy=true;active=false;_redraw()
 if low_motion:operated.emit(action)
 else:
  var tw=create_tween();tw.tween_interval(.38);tw.tween_callback(func():operated.emit(action))
func _release(p:Vector2,via_keyboard:bool):
 if not active:return
 var name=part
 if name in ["MA_Compare","MA_Record"]:
  nodes[name].global_position=start_world
  if via_keyboard or p.distance_to(start)<25.:
   if name=="MA_Record":_emit_action("memetic_verify_transcript" if phase=="verify" else "memetic_commit")
   else:_emit_action("memetic_commit" if order==[0,1,2] else "memetic_wrong")
  else:_reset_grip()
  return
 if not via_keyboard and not dragged:_reset_grip();return
 if kind=="woods":
  var to=destination if via_keyboard else _nearest_slot(p)
  if to<0 or to==from_index:_reset_grip();return
  var other=""
  for n in controls:
   if n!=name and n!="MA_Compare" and nodes[n].global_position.distance_to(slot_positions[to])<.04:other=n;break
  if other.is_empty():_reset_grip();return
  nodes[name].global_position=slot_positions[to];nodes[other].global_position=slot_positions[from_index]
  var tmp=order[to];order[to]=order[from_index];order[from_index]=tmp
  active=false;keyboard=false;part="";focus_index=controls.find(name);draft_changed.emit(order.duplicate());_hint("Listen to the new draft, or compare its syllables to Lena’s original. Press COMPARE when they match.");_redraw();return
 if not via_keyboard and p.distance_to(drop_point())>60.:_reset_grip();return
 nodes[name].global_position=drop_world()
 if kind=="chamber":_cable()
 match kind:
  "studio":_emit_action("memetic_speak_dark" if name=="MA_Phrase1" else "memetic_repeat_prediction")
  "archive":_emit_action("memetic_seal_tape")
  "chamber":_emit_action("memetic_wrong" if phase=="sync" else "memetic_isolate_receiver")
func _keyboard_move(delta:int):
 if part in ["MA_Compare","MA_Record"]:return
 if kind=="woods" and not part in ["MA_Compare","MA_Record"]:
  destination=posmod(destination+delta,3)
  nodes[part].global_position=slot_positions[destination]+Vector3(0,.22,0)
 else:nodes[part].global_position=drop_world()+Vector3(0,.18,0)
 if kind=="chamber":_cable()
 dragged=true;_redraw()
func _gui_input(e:InputEvent):
 if not ready_model or callback_busy:return
 if e is InputEventMouseMotion:
  if active and not keyboard:_move(e.position)
  elif not active:
   var n=_nearest(e.position)
   if not n.is_empty() and controls.find(n)!=focus_index:focus_index=controls.find(n);_redraw_marker()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),e.position,false)
  elif active and not keyboard:
   _move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_begin(_nearest(e.position),e.position,false)
  elif active and not keyboard:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and active and not keyboard:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if active:_reset_grip()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var delta=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  if active and keyboard:_keyboard_move(delta)
  elif not active:focus_index=posmod(focus_index+delta,controls.size());_redraw_marker()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if not active:_begin(controls[focus_index],part_point(controls[focus_index]),true)
  elif keyboard:
   if kind=="woods" and not part in ["MA_Compare","MA_Record"] and not dragged:_reset_grip()
   elif kind!="woods" and not part in ["MA_Record","MA_Compare"] and not dragged:_reset_grip()
   else:_release(drop_point(destination),true)
  accept_event()
