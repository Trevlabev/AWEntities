extends Control
## Three physical field tasks, bound to existing native case actions. Local
## placement is reversible; only the actual witness contact emits a receipt.
signal operated(action:String)
signal cue_changed(text:String)
signal exit_requested
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
const EXPECTED=[1,0,2]
var kind=""
var survey:Dictionary={}
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var image:TextureRect
var marker:Control
var nodes:Dictionary={}
var controls:Array[String]=[]
var origins:Dictionary={}
var ready_model=false
var locked=false
var assigned:Array[int]=[-1,-1,-1]
var filed:Array[bool]=[false,false]
var reference=-1
var coordinates:Array[Vector2i]=[]
var feedback=""
var active=""
var cursor_start=Vector2.ZERO
var start_world=Vector3.ZERO
var dragged=false
var keyboard=false
var focus=0
var destination=0
var return_source=false
var cable_segments:Array[MeshInstance3D]=[]
func configure(mode:String,reduce:bool=false,map:Dictionary={}):
 kind=mode;low_motion=reduce;survey=map
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Physical field evidence / "+kind
 accessibility_description="Select actual component with arrows. Enter to lift, arrows to choose a physical slot, Enter to place; Escape cancels or leaves. When ready, choose the record contact."
 if kind=="survey":
  var points=survey.get("points",[])
  var actual=[]
  for id in ["alder-trail-a","alder-trail-b"]:
   var found=points.filter(func(q):return str(q.id)==id)
   if found.size()==1:actual.append(Vector2i(int(found[0].x),int(found[0].y)))
  coordinates.assign(actual)
  # The printed map is the exact canonical Alder Trail field copy. If a
  # future layout changes, never make a false relationship available.
  if int(survey.get("width",0))!=33 or int(survey.get("height",0))!=24 or actual!=[Vector2i(8,10),Vector2i(14,14)]:
   _fault("The survey copy no longer matches its measured coordinates.");return
 vp=SubViewport.new();vp.name="PhysicalFieldViewport";vp.size=Vector2i(maxi(640,roundi(size.x*2)),maxi(320,roundi(size.y*2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#1b221e");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b9c4ad");env.ambient_light_energy=.56
 var world=WorldEnvironment.new();world.environment=env;vp.add_child(world)
 rig=MATERIALS.load_model("res://assets/ritual-live/field-"+kind+"-live.glb")
 if rig==null:_fault("The physical field apparatus could not be opened.");return
 vp.add_child(rig);MATERIALS.apply(rig)
 var names:Array=[]
 match kind:
  "evidence":
   controls.assign(["FA_Card0","FA_Card1","FA_Card2","FA_Record"])
   names=Array(controls)+["FA_Source0","FA_Source1","FA_Source2","FA_Slot0","FA_Slot1","FA_Slot2"]
  "survey":
   controls.assign(["FA_BearingPin0","FA_BearingPin1","FA_Pin","FA_Record"])
   names=Array(controls)+["FA_Survey0","FA_Survey1","FA_Socket0","FA_Socket1"]
  "warning":
   controls.assign(["FA_Plug","FA_Record"])
   names=Array(controls)+["FA_Dest0","FA_Dest1","FA_LeadAnchor"]
 for n in names:
  var node=rig.find_child(n,true,false) as Node3D
  if node==null:_fault("Missing physical component: "+n);return
  nodes[n]=node;origins[n]=node.global_position
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.10 if kind=="survey" else 3.00;camera.position=Vector3(.16,8.0,5.8);camera.look_at(Vector3(0,.34,0),Vector3.UP);camera.current=true
 for s in [[Vector3(-52,-32,0),1.04,Color("#ffe5ba")],[Vector3(-32,132,0),.49,Color("#b5d2c6")],[Vector3(-20,45,0),.26,Color("#ccb58e")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=s[0];l.light_energy=s[1];l.light_color=s[2]
 image=TextureRect.new();image.texture=vp.get_texture();image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;image.stretch_mode=TextureRect.STRETCH_SCALE;image.mouse_filter=Control.MOUSE_FILTER_IGNORE;image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(image)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 if kind=="warning":
  for i in range(5):
   var m=CylinderMesh.new();m.top_radius=.037;m.bottom_radius=.037;m.radial_segments=10
   var mat=StandardMaterial3D.new();mat.albedo_color=Color("#b09963");mat.roughness=.8;m.material=mat
   var seg=MeshInstance3D.new();seg.mesh=m;rig.add_child(seg);cable_segments.append(seg)
  _cable()
 focus_entered.connect(_redraw_marker);focus_exited.connect(_redraw_marker)
 ready_model=true;_redraw();call_deferred("grab_focus")
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(9,25);l.size=Vector2(size.x-18,45);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func part_point(n:String)->Vector2:
 if not nodes.has(n):return Vector2.ZERO
 return _screen(nodes[n].global_position+Vector3(0,.10,0))
func drop_world(i:int,key:String="")->Vector3:
 if key.is_empty():key=active
 if kind=="evidence":return nodes["FA_Slot"+str(clampi(i,0,2))].global_position+Vector3(0,.07,0)
 if kind=="warning":return nodes["FA_Dest"+str(clampi(i,0,1))].global_position+Vector3(0,.18,0)
 var p:Vector3=nodes["FA_Socket"+str(clampi(i,0,1))].global_position
 # Keep separate survey markers visible when the route pin lands beside one.
 return p+Vector3(.12,.065,0) if key=="FA_Pin" else p+Vector3(0,.03,0)
func drop_point(i:int,key:String="")->Vector2:return _screen(drop_world(i,key)+Vector3(0,.09,0))
func ready()->bool:
 match kind:
  "evidence":return assigned==EXPECTED
  "survey":return filed[0] and filed[1] and reference in [0,1]
  "warning":return reference in [0,1]
 return false
func _allowed(n:String)->bool:
 if kind=="survey":
  if n.begins_with("FA_BearingPin"):return not filed[int(n.right(1))]
  if n=="FA_Pin":return filed[0] and filed[1]
 return true
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for n in controls:
  if not _allowed(n):continue
  var d=p.distance_to(part_point(n));var radius=46.0 if n.begins_with("FA_Card") else 20.0 if n.begins_with("FA_BearingPin") else 29.0
  if d<dist and d<radius:dist=d;best=n
 return best
func _nearest_dest(p:Vector2)->int:
 var best=-1;var dist=INF;var count=3 if kind=="evidence" else 2
 for i in range(count):
  var d=p.distance_to(drop_point(i,active));var radius=40.0 if kind=="evidence" else 22.0 if kind=="survey" else 53.0
  if d<dist and d<radius:dist=d;best=i
 return best
func _draw_marker():
 if not ready_model or locked or not has_focus():return
 var n=active if not active.is_empty() else controls[focus]
 var at=part_point(n);marker.draw_arc(at,18 if n=="FA_Record" or kind=="survey" else 23,-PI*.96,PI*.96,32,Color("#d4bd7c"),1,true)
 if not active.is_empty() and n!="FA_Record":
  var to=_screen(origins[n]) if return_source else drop_point(destination,n)
  marker.draw_arc(to,17 if kind=="survey" else 25,-PI,PI,32,Color("#8bc5a5"),1,true);marker.draw_dashed_line(at,to,Color("#b7c3a095"),1,5,true)
func _redraw_marker():
 if is_instance_valid(marker):marker.queue_redraw()
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 _redraw_marker()
func _hint(t:String):feedback=t;cue_changed.emit(t);_redraw_marker()
func _cable():
 if cable_segments.is_empty():return
 var a:Vector3=nodes.FA_LeadAnchor.global_position;var b:Vector3=nodes.FA_Plug.global_position+Vector3(0,.14,0)
 var pts:Array[Vector3]=[a]
 for i in range(1,5):
  var t=float(i)/5.;var v=a.lerp(b,t);v.z+=.32*sin(t*PI);v.y=maxf(v.y,.44);pts.append(v)
 pts.append(b)
 for i in range(5):
  var seg=cable_segments[i];var d=pts[i+1]-pts[i];seg.mesh.height=maxf(.001,d.length());seg.global_position=(pts[i+1]+pts[i])*.5
  if d.length()>.001:seg.global_basis=Basis.looking_at(d.normalized(),Vector3.UP if absf(d.normalized().dot(Vector3.UP))<.97 else Vector3.RIGHT)*Basis(Vector3.RIGHT,PI*.5)
func _begin(n:String,p:Vector2,key:bool):
 if locked or n.is_empty() or not _allowed(n):return
 focus=controls.find(n)
 if n=="FA_Record" and not ready():_hint("The independent evidence must be placed first.");return
 active=n;keyboard=key;cursor_start=p;start_world=nodes[n].global_position;dragged=false;return_source=false;destination=maxi(0,reference)
 if n=="FA_Record":nodes[n].position.y-=.045
 _redraw()
func _move(p:Vector2):
 if active.is_empty() or active=="FA_Record":return
 if p.distance_to(cursor_start)>6.:dragged=true
 var d=_nearest_dest(p)
 if d>=0:destination=d
 return_source=kind=="evidence" and p.distance_to(_screen(origins[active]))<27
 var ray=camera.project_ray_origin(p/size*Vector2(vp.size));var dir=camera.project_ray_normal(p/size*Vector2(vp.size));var t=(start_world.y+.18-ray.y)/dir.y if absf(dir.y)>.001 else 0.
 nodes[active].global_position=ray+dir*t
 if kind=="warning":_cable()
 _redraw()
func _cancel():
 if not active.is_empty():nodes[active].global_position=start_world
 active="";keyboard=false;dragged=false;return_source=false
 if kind=="warning":_cable()
 _redraw()
func _commit():
 if not ready() or locked:return
 locked=true;active="";_redraw()
 var a="compare" if kind=="evidence" else ("region_commit" if reference==0 else "region_wrong") if kind=="survey" else ("relay_preserve" if reference==0 else "relay_quiet")
 if low_motion:operated.emit(a)
 else:
  var tw=create_tween();tw.tween_interval(.35);tw.tween_callback(func():operated.emit(a))
func _release(p:Vector2,key:bool):
 if active.is_empty():return
 var name=active
 if name=="FA_Record":
  nodes[name].global_position=start_world;active="";keyboard=false;_redraw()
  if key or p.distance_to(cursor_start)<26:_commit()
  return
 if not dragged:_cancel();return
 if kind=="evidence" and return_source:
  var card=int(name.right(1))
  for i in range(3):
   if assigned[i]==card:assigned[i]=-1
  nodes[name].global_position=origins[name];active="";keyboard=false;_hint("Record returned to the original tray.");_redraw();return
 var dst=destination if key else _nearest_dest(p)
 if dst<0:_cancel();return
 if kind=="evidence":
  var card=int(name.right(1));var previous=assigned[dst]
  for j in range(3):
   if assigned[j]==card:assigned[j]=-1
  if previous>=0 and previous!=card:nodes["FA_Card"+str(previous)].global_position=origins["FA_Card"+str(previous)]
  assigned[dst]=card;nodes[name].global_position=drop_world(dst,name)
  _hint("Three independent sources agree. Press the record contact." if ready() else "That record does not establish this proposition. Try another relation." if card!=EXPECTED[dst] else "Independent record placed. Continue comparison.")
 elif kind=="survey":
  if name.begins_with("FA_BearingPin"):
   var i=int(name.right(1))
   if dst!=i:_cancel();_hint("Bearing mismatch. Use the original measured E/S coordinate.");return
   filed[i]=true;nodes[name].global_position=drop_world(dst,name)
   _hint("Both measurements placed. Pin the stable reference." if filed[0] and filed[1] else "Measured bearing recorded locally. Place the other.")
  else:
   reference=dst;nodes[name].global_position=drop_world(dst,name);_hint("The reference has been marked. Press the physical record contact.")
 else:
  reference=dst;nodes[name].global_position=drop_world(dst,name);_cable()
  _hint("Monitor the upper channel; do not record household voices. File the warning." if reference==0 else "Disconnect the upper channel and file the safe lower advisory.")
 active="";keyboard=false;dragged=false
 if ready():focus=controls.find("FA_Record")
 else:
  for i in range(controls.size()):
   var n=controls[i]
   if kind=="evidence" and n.begins_with("FA_Card") and int(n.right(1)) in assigned:continue
   if _allowed(n) and n!="FA_Record" and not n==name:focus=i;break
 _redraw()
func _key_move(delta:int,vertical:bool):
 if active=="FA_Record":return
 dragged=true
 if vertical and kind=="evidence":
  return_source=delta<0
 else:
  return_source=false;destination=posmod(destination+delta,3) if kind=="evidence" else 0 if delta<0 else 1
 nodes[active].global_position=(origins[active] if return_source else drop_world(destination,active))+Vector3(0,.18,0)
 if kind=="warning":_cable()
 _redraw()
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
  if keyboard and not active.is_empty():_key_move(d,e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"))
  elif active.is_empty():
   for i in range(controls.size()):
    focus=posmod(focus+d,controls.size())
    if _allowed(controls[focus]):break
   _redraw_marker()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active.is_empty():_begin(controls[focus],part_point(controls[focus]),true)
  elif keyboard:
   if active!="FA_Record" and not dragged:_cancel()
   else:_release(drop_point(destination,active),true)
  accept_event()
