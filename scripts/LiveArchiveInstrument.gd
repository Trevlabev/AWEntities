extends Control
## Rendered original document folio, photographic comparative desk and
## read-only receiver. The native case alone authorizes all durable changes.
signal submitted(payload:Array)
signal cue_changed(text:String)
signal record_read(index:int)
signal correlation_link(card:int,claim:int)
signal correlation_clear
signal correlation_focus(card:int)
signal exit_requested
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
const ORDINARY=["authorization","geometry","acceptance"]
const CRISIS=["water","fracture","fold"]
const SOURCE_IDS=["source","local"]
const SOURCE_LINES=[
 "The source warning preceded the flood response. Original timing retained; no inevitable outcome.",
 "Recorded destination: INTERSTICE CONTAINMENT. Date: TOMORROW. Local bank altered; event not observed."
]
var kind=""
var pair_ids:Array=SOURCE_IDS.duplicate()
var pair_lines:Array=SOURCE_LINES.duplicate()
var custom_pair=false
var pair_captions=["ALDER / AB-04","RIDGE / BR-02"]
var direct_stop=-1
var direct_stop_origin=Vector2.ZERO
var reading_only=false
var low_motion=false
var photos:Array=[]
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var image:TextureRect
var marker:Control
var nodes={}
var origins={}
var controls:Array[String]=[]
var ready_model=false
var locked=false
var assigned:Array[int]=[-1,-1,-1]
var seen:Array[int]=[]
var category=-1
var focus_idx=0
var active=""
var start_world=Vector3.ZERO
var pointer_start=Vector2.ZERO
var dragged=false
var keyboard=false
var target=0
var feedback=""
var recovered:Array[bool]=[]
var correlation_filed=false
func configure(mode:String,source:Array,reading:bool=false,reduce:bool=false):
 kind=mode;photos=source;reading_only=reading;low_motion=reduce
func configure_pair(ids:Array,lines:Array,reduce:bool=false,captions:Array=[]):
 kind="return";low_motion=reduce;reading_only=false
 if ids.size()==2 and lines.size()==2:pair_ids=ids.duplicate();pair_lines=lines.duplicate();custom_pair=true
 if captions.size()==2:pair_captions=captions.duplicate()
func configure_correlation(found:Array,placed:Array,closed:bool,reduce:bool=false):
 kind="correlation";recovered.assign(found);assigned.assign(placed);correlation_filed=closed;low_motion=reduce
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Physical archival instrument / "+kind
 accessibility_description="Use the real parts. Arrows select, Enter lifts, arrows choose a destination, Enter places. Select RECORD and press Enter again to file. Escape cancels."
 vp=SubViewport.new();vp.name="ArchiveInstrumentViewport";vp.size=Vector2i(maxi(640,roundi(size.x*2)),maxi(320,roundi(size.y*2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#1a2220");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b9c4ad");env.ambient_light_energy=.58
 var w=WorldEnvironment.new();w.environment=env;vp.add_child(w)
 rig=MATERIALS.load_model("res://assets/ritual-live/paradox-correlation-live.glb" if kind=="correlation" else "res://assets/ritual-live/archive-"+kind+"-live.glb")
 if rig==null:_fault("The original instrument could not be opened.");return
 vp.add_child(rig);MATERIALS.apply(rig)
 var names:Array=[]
 match kind:
  "ordinary":
   if reading_only:
    for i in range(photos.size()):controls.append("AR_Photo"+str(i))
   else:controls.assign(["AR_Card0","AR_Card1","AR_Card2"])
   controls.append("AR_Record");names=Array(controls)+["AR_Slot0","AR_Photo0","AR_Photo1","AR_Card0","AR_Card1","AR_Card2"]
  "crisis":
   controls.assign(["AR_Card0","AR_Card1","AR_Card2","AR_Record"]);names=Array(controls)+["AR_Photo0","AR_Photo1","AR_Photo2","AR_Slot0","AR_Slot1","AR_Slot2"]
  "return":
   controls.assign(["AR_Head","AR_Record"]);names=Array(controls)+["AR_Stop0","AR_Stop1","AR_Witness0","AR_Witness1"]
  "correlation":
   controls.assign(["AR_Card0","AR_Card1","AR_Card2","AR_Reset","AR_Record"]);names=Array(controls)+["AR_Slot0","AR_Slot1","AR_Slot2"]
 for n in names:
  if nodes.has(n):continue
  var v=rig.find_child(n,true,false) as Node3D
  if v==null:_fault("Missing physical part: "+n);return
  nodes[n]=v;origins[n]=v.global_position
 if kind=="ordinary":
  for i in range(2):
   var n=nodes["AR_Photo"+str(i)] as MeshInstance3D
   if i>=photos.size():n.hide();continue
   _photo(n,photos[i],false)
  if photos.size()==1:
   var n=nodes.AR_Photo0 as MeshInstance3D
   n.global_position.x=(nodes.AR_Photo0.global_position.x+nodes.AR_Photo1.global_position.x)*.5
   n.scale*=1.30;origins.AR_Photo0=n.global_position
 elif kind=="crisis":
  for i in range(3):
   if i<photos.size():_photo(nodes["AR_Photo"+str(i)],photos[i],true)
 elif kind=="return":
  for i in range(2):_witness(i,false)
 elif kind=="correlation":
  for i in range(3):
   if not recovered[i]:nodes["AR_Card"+str(i)].hide()
  for i in range(3):
   if assigned[i]>=0:nodes["AR_Card"+str(assigned[i])].global_position=drop_world(i)
  locked=correlation_filed
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.23 if kind in ["crisis","correlation"] else 3.12;camera.position=Vector3(.10,8.4,5.8);camera.look_at(Vector3(0,.36,0),Vector3.UP);camera.current=true
 if custom_pair:
  # Replace the real engraved/caption mesh at its exact paper location.
  # The original return-mode model remains untouched for other cases.
  for part in rig.find_children("*","MeshInstance3D",true,false):
   var part_name=str(part.name).replace("_"," ")
   if not (part_name.begins_with("Actual record caption") or part_name.begins_with("Original timing annotation")):continue
   var which=0 if part.global_position.x<.7 else 1
   var caption=part_name.begins_with("Actual record caption")
   var legend=Label3D.new();legend.name=("PairLegend" if caption else "PairTime")+str(which)
   legend.text=str(pair_captions[which]) if caption else ("TRACE A / READ ONLY" if which==0 else "TRACE B / READ ONLY")
   legend.font_size=29 if caption else 23;legend.pixel_size=.0046;legend.outline_size=0;legend.modulate=Color("#403021")
   legend.rotation.x=-PI*.5;legend.shaded=false;rig.add_child(legend)
   legend.global_position=part.global_position+Vector3(0,.022,0);part.hide()
 for s in [[Vector3(-52,-32,0),1.04,Color("#ffe5ba")],[Vector3(-32,132,0),.49,Color("#b5d2c6")],[Vector3(-20,45,0),.26,Color("#ccb58e")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=s[0];l.light_energy=s[1];l.light_color=s[2]
 image=TextureRect.new();image.texture=vp.get_texture();image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_SCALE;image.mouse_filter=Control.MOUSE_FILTER_IGNORE;image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(image)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 focus_entered.connect(_redraw);focus_exited.connect(_redraw)
 ready_model=true
 if kind=="correlation":_next_focus()
 _redraw();call_deferred("grab_focus")
func _photo(n:MeshInstance3D,original:Texture2D,crop:bool):
 if original==null:return
 var im=original.get_image()
 if im==null or im.is_empty():return
 if im.is_compressed():im.decompress()
 if crop:
  var bounds=im.get_used_rect()
  if bounds.has_area():im=im.get_region(bounds)
  var paper=Image.create(640,594,false,Image.FORMAT_RGBA8);paper.fill(Color("#1d2825"))
  var sz=Vector2(im.get_size())*minf(608.0/im.get_width(),560.0/im.get_height())
  im.convert(Image.FORMAT_RGBA8);im.resize(roundi(sz.x),roundi(sz.y),Image.INTERPOLATE_LANCZOS)
  paper.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),(paper.get_size()-im.get_size())/2);im=paper
 var mat=StandardMaterial3D.new();mat.albedo_texture=ImageTexture.create_from_image(im);mat.albedo_color=Color.WHITE;mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mat.roughness=.9
 n.set_surface_override_material(0,mat)
var witness_materials:Dictionary={}
func _witness(i:int,read:bool):
 var v=nodes["AR_Witness"+str(i)] as MeshInstance3D
 var mat=witness_materials.get(i) as StandardMaterial3D
 if mat==null:
  mat=StandardMaterial3D.new();mat.roughness=.47;mat.emission_enabled=true;mat.emission=Color("#80b49a")
  witness_materials[i]=mat;v.set_surface_override_material(0,mat)
 mat.albedo_color=Color("#97d6b5") if read else Color("#294d42")
 mat.emission_energy_multiplier=.3 if read else 0.
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(9,25);l.size=Vector2(size.x-18,45);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func part_point(n:String)->Vector2:
 return _screen(nodes[n].global_position+Vector3(0,.08,0)) if nodes.has(n) else Vector2.ZERO
func drop_world(i:int)->Vector3:
 if kind=="return":return nodes["AR_Stop"+str(clampi(i,0,1))].global_position
 return nodes["AR_Slot"+str(0 if kind=="ordinary" else clampi(i,0,2))].global_position+Vector3(0,.075,0)
func drop_point(i:int)->Vector2:return _screen(drop_world(i)+Vector3(0,.09,0))
func can_file()->bool:
 if kind=="ordinary":return seen.size()==photos.size() if reading_only else category>=0
 if kind=="return":return seen.size()==2
 if kind=="correlation":return not correlation_filed and not assigned.has(-1)
 return not assigned.has(-1)
func _allowed(n:String)->bool:
 if kind=="correlation" and n.begins_with("AR_Card"):return recovered[int(n.right(1))]
 return not (n.begins_with("AR_Photo") and int(n.right(1)) in seen)
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for n in controls:
  if not _allowed(n):continue
  var d=p.distance_to(part_point(n))
  var radius=46.0 if n.begins_with("AR_Photo") else 35.0 if n.begins_with("AR_Card") else 26.0
  if d<dist and d<radius:dist=d;best=n
 return best
func _destination(p:Vector2)->int:
 var best=-1;var dist=INF
 for i in range(1 if kind=="ordinary" else 2 if kind=="return" else 3):
  var d=p.distance_to(drop_point(i))
  if d<dist and d<43.:dist=d;best=i
 return best
func _draw_marker():
 if not ready_model or locked or not has_focus():return
 var n=active if not active.is_empty() else controls[focus_idx]
 marker.draw_arc(part_point(n),18 if n=="AR_Record" else 23,-PI*.95,PI*.95,32,Color("#d4bd7c"),1,true)
 if not active.is_empty() and not active.begins_with("AR_Photo") and active!="AR_Record" and active!="AR_Reset":
  marker.draw_arc(drop_point(target),20,-PI,PI,32,Color("#8bc5a5"),1,true)
  marker.draw_dashed_line(part_point(n),drop_point(target),Color("#b7c3a095"),1,5,true)
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(marker):marker.queue_redraw()
func _hint(t:String):
 feedback=t;cue_changed.emit(t);_redraw()
func _begin(n:String,p:Vector2,key:bool):
 if locked or n.is_empty() or not _allowed(n):return
 focus_idx=controls.find(n)
 if n=="AR_Record" and not can_file():
  _hint("Preserve every independent reading before filing.");return
 active=n;pointer_start=p;start_world=nodes[n].global_position;keyboard=key;dragged=false;target=0
 if n in ["AR_Record","AR_Reset"]:nodes[n].position.y-=.045
 elif n.begins_with("AR_Photo"):nodes[n].position.y+=.13
 if kind=="correlation" and n.begins_with("AR_Card"):correlation_focus.emit(int(n.right(1)))
 _redraw()
func _move(p:Vector2):
 if active.is_empty() or active in ["AR_Record","AR_Reset"] or active.begins_with("AR_Photo"):return
 if p.distance_to(pointer_start)>5.:dragged=true
 var d=_destination(p)
 if d>=0:target=d
 var ray=camera.project_ray_origin(p/size*Vector2(vp.size));var dir=camera.project_ray_normal(p/size*Vector2(vp.size));var t=(start_world.y+.12-ray.y)/dir.y if absf(dir.y)>.001 else 0.
 var at=ray+dir*t
 if kind=="return":
  at.x=clampf(at.x,drop_world(0).x,drop_world(1).x);at.y=origins.AR_Head.y;at.z=origins.AR_Head.z
 nodes[active].global_position=at;_redraw()
func _cancel():
 if not active.is_empty():nodes[active].global_position=start_world
 active="";keyboard=false;dragged=false;_redraw()
func _file():
 if not can_file() or locked:return
 locked=true;active="";_redraw()
 var payload:Array=[]
 if kind=="ordinary":payload=["inspect" if reading_only else ORDINARY[category]]
 elif kind=="return":
  for i in seen:payload.append(pair_ids[i])
 elif kind=="correlation":payload=assigned.duplicate()
 else:
  for i in assigned:payload.append(CRISIS[i])
 if low_motion:submitted.emit(payload)
 else:
  var tw=create_tween();tw.tween_interval(.28);tw.tween_callback(func():submitted.emit(payload))
func retry(t:String):
 locked=false;_hint(t);grab_focus()
func _release(p:Vector2,key:bool):
 if active.is_empty():return
 var n=active
 if n=="AR_Reset":
  nodes[n].global_position=start_world;active="";keyboard=false
  if key or p.distance_to(pointer_start)<26.:
   assigned=[-1,-1,-1]
   for i in range(3):nodes["AR_Card"+str(i)].global_position=origins["AR_Card"+str(i)]
   correlation_clear.emit();_next_focus();_redraw()
  return
 if n=="AR_Record":
  nodes[n].global_position=start_world;active="";keyboard=false;_redraw()
  if key or p.distance_to(pointer_start)<26.:_file()
  return
 if n.begins_with("AR_Photo"):
  nodes[n].global_position=start_world
  if key or p.distance_to(pointer_start)<40.:
   var i=int(n.right(1))
   if not seen.has(i):seen.append(i)
   _hint("Original reading examined. Press the record contact." if can_file() else "First original examined. Inspect the independent second page.")
  active="";keyboard=false;_next_focus();_redraw();return
 if not dragged:_cancel();return
 var dst=target if key else _destination(p)
 if dst<0:_cancel();return
 if kind=="ordinary":
  var i=int(n.right(1))
  if category>=0 and category!=i:nodes["AR_Card"+str(category)].global_position=origins["AR_Card"+str(category)]
  category=i;nodes[n].global_position=drop_world(0)
  _hint("Annotation placed beside the preserved original. Press the physical record contact.")
 elif kind in ["crisis","correlation"]:
  var i=int(n.right(1));var prior=assigned[dst]
  if prior>=0 and prior!=i:nodes["AR_Card"+str(prior)].global_position=origins["AR_Card"+str(prior)]
  for j in range(3):
   if assigned[j]==i:assigned[j]=-1
  assigned[dst]=i;nodes[n].global_position=drop_world(dst)
  if kind=="correlation":
   correlation_link.emit(i,dst)
   _hint("All three propositions have records. Check the source evidence and file." if can_file() else "Record placed. Continue independent comparison.")
  else:_hint("All three readings placed. Check the photographs and press RECORD." if can_file() else "Reading placed. Match the remaining original photographs.")
 else:
  nodes[n].global_position=drop_world(dst)
  if not seen.has(dst):
   seen.append(dst);_witness(dst,true);record_read.emit(dst)
  _hint(str(pair_lines[dst])+(" Both originals read; file." if can_file() else " Move the head to the other record."))
 active="";keyboard=false;dragged=false;_next_focus();_redraw()
func _next_focus():
 if can_file():focus_idx=controls.find("AR_Record");return
 if kind=="return":focus_idx=0;return
 for i in range(controls.size()):
  if controls[i].begins_with("AR_Card") and int(controls[i].right(1)) in assigned:continue
  if _allowed(controls[i]) and not controls[i] in ["AR_Record","AR_Reset"]:focus_idx=i;return
 if kind=="correlation":focus_idx=controls.find("AR_Reset")
func _key_move(delta:int):
 if active in ["AR_Record","AR_Reset"] or active.begins_with("AR_Photo"):return
 dragged=true
 target=posmod(target+delta,3) if kind in ["crisis","correlation"] else (0 if delta<0 else 1) if kind=="return" else 0
 nodes[active].global_position=drop_world(target)+(Vector3.ZERO if kind=="return" else Vector3(0,.15,0));_redraw()
# A tap on a physical stop is an equivalent manipulation of the rail.
# This helps touch and slower browser renderers without filing on press.
func _press_pointer(at:Vector2):
 direct_stop=-1
 var part=_nearest(at)
 if kind=="return" and part!="AR_Head" and part!="AR_Record":
  var dst=_destination(at)
  if dst>=0 and at.distance_to(drop_point(dst))<33.0:
   direct_stop=dst;direct_stop_origin=at;target=dst;focus_idx=controls.find("AR_Head");_redraw();return
 _begin(part,at,false)
func _release_pointer(at:Vector2):
 if direct_stop>=0:
  var stop=direct_stop;direct_stop=-1
  if at.distance_to(direct_stop_origin)<24.0 and _destination(at)==stop:
   _begin("AR_Head",part_point("AR_Head"),true)
   target=stop;dragged=true;_release(drop_point(stop),true)
  else:_redraw()
  return
 if not active.is_empty() and not keyboard:_move(at);_release(at,false)
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  if not keyboard:_move(e.position)
  if active.is_empty():
   var n=_nearest(e.position)
   if not n.is_empty() and focus_idx!=controls.find(n):
    focus_idx=controls.find(n)
    if kind=="correlation" and n.begins_with("AR_Card"):correlation_focus.emit(int(n.right(1)))
    _redraw()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_press_pointer(e.position)
  else:_release_pointer(e.position)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:_press_pointer(e.position)
  else:_release_pointer(e.position)
  accept_event();return
 if e is InputEventScreenDrag and not active.is_empty() and not keyboard:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if direct_stop>=0:direct_stop=-1;_redraw()
  elif not active.is_empty():_cancel()
  else:exit_requested.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var d=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  if keyboard and not active.is_empty():_key_move(d)
  elif active.is_empty():
   for i in range(controls.size()):
    focus_idx=posmod(focus_idx+d,controls.size())
    if _allowed(controls[focus_idx]):break
   _redraw()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active.is_empty():_begin(controls[focus_idx],part_point(controls[focus_idx]),true)
  elif keyboard:
   if not active in ["AR_Record","AR_Reset"] and not active.begins_with("AR_Photo") and not dragged:_cancel()
   else:_release(drop_point(target) if not active.begins_with("AR_Photo") else part_point(active),true)
  accept_event()

