extends Control
## Eight optional field studies. The authored physical instrument is the
## interaction surface. The established AnomalyRules and host State retain
## all puzzle logic and durable authority.
signal completed(id:String,finding:String,inputs:Array)
signal dismissed
signal cue_changed(text:String)
const RULES=preload("res://coherence/PARADOX/runtime/AnomalyRules.gd")
const MATERIALS=preload("res://scripts/LiveObjectMaterials.gd")
const MODES=["clock","mail","radio","register","gallery","lost","path","index"]
var definition={}
var state={}
var kind=""
var low_motion=false
var vp:SubViewport
var rig:Node3D
var camera:Camera3D
var view:TextureRect
var marker:Control
var nodes={}
var origins={}
var bases={}
var controls:Array[String]=[]
var ready_model=false
var locked=false
var selected=0
var active=""
var keyboard=false
var dragged=false
var pointer_start=Vector2.ZERO
var start_world=Vector3.ZERO
var start_basis=Basis.IDENTITY
var status=""
var active_tween:Tween
var motion_part=""
func configure(d:Dictionary,reduce:bool=false):
 definition=d.duplicate(true);state=RULES.start(definition);kind=str(d.id).trim_prefix("coh-par-");low_motion=reduce
func _ready():
 focus_mode=FOCUS_ALL;mouse_filter=MOUSE_FILTER_STOP
 accessibility_name="Physical optional field study / "+str(definition.title)
 accessibility_description="Use the original physical apparatus. Arrow keys select a part. Enter lifts or presses it. For removable pieces, choose the read socket with arrows and Enter to seat. Press the record contact to file."
 if not MODES.has(kind):_fault("Original study apparatus not available.");return
 vp=SubViewport.new();vp.name="PhysicalOptionalViewport";vp.size=Vector2i(maxi(640,roundi(size.x*2)),maxi(320,roundi(size.y*2)));vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ONCE;vp.msaa_3d=Viewport.MSAA_2X;preload("res://scripts/RitualPhysicalUI.gd").configure_viewport(vp,size);add_child(vp)
 var env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("#1b2221");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("#b9c4ad");env.ambient_light_energy=.57
 var w=WorldEnvironment.new();w.environment=env;vp.add_child(w)
 rig=MATERIALS.load_model("res://assets/ritual-live/paradox-"+kind+"-live.glb")
 if rig==null:_fault("The physical study instrument could not be opened.");return
 vp.add_child(rig);MATERIALS.apply(rig)
 for i in range(definition.actions.size()):controls.append("PX_Action"+str(i))
 controls.append_array(["PX_Reset","PX_Hint","PX_Record"])
 var names=controls.duplicate()
 if kind in ["clock","mail","path"]:names.append("PX_Slot")
 if kind!="mail":
  for i in range(int(definition.get("width",definition.solution.size()))):names.append("PX_Stage"+str(i))
 else:names.append("PX_Stage0")
 for name in names:
  var n=rig.find_child(name,true,false) as Node3D
  if n==null:_fault("Missing physical part: "+name);return
  nodes[name]=n;origins[name]=n.global_position;bases[name]=n.basis
 camera=Camera3D.new();vp.add_child(camera);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3.25;camera.position=Vector3(.14,8.4,5.8);camera.look_at(Vector3(0,.34,0),Vector3.UP);camera.current=true
 for s in [[Vector3(-52,-32,0),1.04,Color("#ffe5ba")],[Vector3(-32,132,0),.49,Color("#b5d2c6")],[Vector3(-20,45,0),.26,Color("#ccb58e")]]:
  var l=DirectionalLight3D.new();vp.add_child(l);l.rotation_degrees=s[0];l.light_energy=s[1];l.light_color=s[2]
 view=TextureRect.new();view.texture=vp.get_texture();view.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;view.stretch_mode=TextureRect.STRETCH_SCALE;view.mouse_filter=Control.MOUSE_FILTER_IGNORE;view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(view)
 marker=Control.new();marker.mouse_filter=Control.MOUSE_FILTER_IGNORE;marker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(marker);marker.draw.connect(_draw_marker)
 focus_entered.connect(_redraw);focus_exited.connect(_redraw)
 ready_model=true;_update_lamps();_redraw();call_deferred("grab_focus")
func _fault(t:String):
 var l=Label.new();l.text=t;l.position=Vector2(9,25);l.size=Vector2(size.x-18,45);l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;add_child(l)
func _screen(p:Vector3)->Vector2:return camera.unproject_position(p)/Vector2(vp.size)*size
func part_point(name:String)->Vector2:
 return _screen(nodes[name].global_position+Vector3(0,.10,0)) if nodes.has(name) else Vector2.ZERO
func slot_point()->Vector2:return _screen(nodes.PX_Slot.global_position+Vector3(0,.09,0)) if nodes.has("PX_Slot") else Vector2.ZERO
func _is_drag(name:String)->bool:
 if not name.begins_with("PX_Action"):return false
 var i=int(name.right(1))
 return (kind=="clock" and i in [0,1]) or kind in ["mail","path"]
func _is_axis(name:String)->bool:return name.begins_with("PX_Action") and kind in ["gallery","register","index"]
func _allowed(name:String)->bool:
 if name.begins_with("PX_Action") and state.solved:return false
 return true
func _nearest(p:Vector2)->String:
 var best="";var dist=INF
 for name in controls:
  if not _allowed(name):continue
  var d=p.distance_to(part_point(name))
  var radius=43. if name.begins_with("PX_Action") else 21.
  if d<dist and d<radius:dist=d;best=name
 return best
func _draw_marker():
 if not ready_model or locked or not has_focus():return
 var n=active if not active.is_empty() else controls[selected]
 marker.draw_arc(part_point(n),19. if n.begins_with("PX_Action") else 16.,-PI*.95,PI*.95,32,Color("#d4bd7c"),1,true)
 if not active.is_empty() and _is_drag(active):
  marker.draw_arc(slot_point(),24,-PI,PI,32,Color("#8dcbb0"),1,true);marker.draw_dashed_line(part_point(n),slot_point(),Color("#afc8ad95"),1,6,true)
func _redraw():
 if is_instance_valid(vp):vp.render_target_update_mode=SubViewport.UPDATE_ONCE
 if is_instance_valid(marker):marker.queue_redraw()
func _hint(t:String):
 status=t;cue_changed.emit(t);_redraw()
var lamp_materials:Dictionary={}
func _lamp(i:int,on:bool):
 var k="PX_Stage"+str(i)
 if not nodes.has(k):return
 var mesh=nodes[k] as MeshInstance3D
 var m=lamp_materials.get(i) as StandardMaterial3D
 if m==null:
  m=StandardMaterial3D.new();m.roughness=.46;m.emission_enabled=true;m.emission=Color("#76c7a1")
  lamp_materials[i]=m;mesh.set_surface_override_material(0,m)
 m.albedo_color=Color("#9de4bc") if on else Color("#243d39")
 m.emission_energy_multiplier=.45 if on else 0.
func _update_lamps():
 var mode=str(definition.mode)
 var count=int(definition.get("width",definition.solution.size())) if kind!="mail" else 1
 for i in range(count):
  var lit=false
  if mode in ["mirror","balance","toggle"]:lit=(int(state.mask)&(1<<i))!=0
  elif mode=="observe":lit=state.seen.has(i)
  elif mode=="compare":lit=state.solved
  else:lit=i<int(state.step)
  _lamp(i,lit)
 _redraw()
func _begin(name:String,p:Vector2,key:bool):
 if locked or name.is_empty() or not _allowed(name):return
 if is_instance_valid(active_tween) and active_tween.is_valid():
  active_tween.kill()
  if not motion_part.is_empty():nodes[motion_part].global_position=origins[motion_part]
  motion_part=""
 selected=controls.find(name)
 if name=="PX_Record" and not state.solved:_hint("The independent finding is not yet established. "+str(RULES.readout(definition,state)));return
 active=name;pointer_start=p;keyboard=key;dragged=false;start_world=nodes[name].global_position;start_basis=nodes[name].basis
 if _is_drag(name):nodes[name].global_position.y+=.13
 elif _is_axis(name):nodes[name].rotate_object_local(Vector3.RIGHT,.18)
 else:nodes[name].position.y-=.036
 _redraw()
func _move(p:Vector2):
 if active.is_empty():return
 if p.distance_to(pointer_start)>5.:dragged=true
 if _is_drag(active):
  var ray=camera.project_ray_origin(p/size*Vector2(vp.size));var dir=camera.project_ray_normal(p/size*Vector2(vp.size));var t=(start_world.y+.13-ray.y)/dir.y if absf(dir.y)>.001 else 0.
  nodes[active].global_position=ray+dir*t
 elif _is_axis(active):
  nodes[active].basis=start_basis.rotated(Vector3.RIGHT,clampf((p.y-pointer_start.y)/50.,-.75,.75))
 _redraw()
func _restore_active():
 if not active.is_empty():nodes[active].global_position=start_world;nodes[active].basis=start_basis
 active="";dragged=false;keyboard=false;_redraw()
func _finish_action(name:String):
 if name=="PX_Reset":
  state=RULES.start(definition)
  for part in controls:nodes[part].global_position=origins[part];nodes[part].basis=bases[part]
  selected=0;_update_lamps();_hint("Independent study reset. The original world remains unchanged.");return
 if name=="PX_Hint":_hint(str(definition.hint));return
 if name=="PX_Record":
  if not state.solved:return
  locked=true;completed.emit(str(definition.id),str(definition.result),state.log.duplicate());return
 if not name.begins_with("PX_Action"):return
 if state.log.size()>=256:_hint("Study limit reached. Press the reset contact to begin again.");return
 var i=int(name.right(1));var old=state.duplicate(true)
 state=RULES.act(definition,state,i)
 var n=nodes[name] as Node3D
 if _is_axis(name):
  var b:Basis=bases[name]
  # The mechanical controls retain their physical orientation as the
  # native action log advances, while lamps display the authoritative mask.
  var nturn=state.log.count(i)%2
  n.basis=b.rotated(Vector3.RIGHT,.36 if nturn==1 else 0.)
 elif _is_drag(name):
  if not low_motion:
   n.global_position=nodes.PX_Slot.global_position+Vector3(0,.12,0)
   motion_part=name;active_tween=create_tween();active_tween.tween_property(n,"global_position",origins[name],.24).set_trans(Tween.TRANS_SINE);active_tween.parallel().tween_method(func(_a):_redraw(),0.,1.,.24)
  else:n.global_position=origins[name]
 elif not low_motion:
  n.global_position.y-=.045;motion_part=name;active_tween=create_tween();active_tween.tween_property(n,"global_position",origins[name],.18);active_tween.parallel().tween_method(func(_a):_redraw(),0.,1.,.18)
 _update_lamps()
 var result=str(RULES.readout(definition,state))
 if state.solved:
  selected=controls.find("PX_Record");_hint("Finding established. Press the physical record contact.");return
 if str(definition.mode) in ["sequence","route","echo"] and int(state.step)<=int(old.step):result="The reference did not agree. "+result
 if str(definition.mode)=="compare":result="That claim is unsupported by the retained evidence."
 _hint(result)
func _release(p:Vector2,key:bool):
 if active.is_empty():return
 var name=active;var valid=false
 if _is_drag(name):valid=dragged and (key or p.distance_to(slot_point())<=43.)
 elif _is_axis(name):valid=key or p.distance_to(pointer_start)<30. or dragged
 else:valid=key or p.distance_to(pointer_start)<32.
 _restore_active()
 if valid:_finish_action(name)
 elif _is_drag(name):_hint("A record must be seated in the actual reading socket. Nothing was spent.")
func _key_move(delta:int):
 if active.is_empty():return
 if _is_drag(active):
  dragged=true;nodes[active].global_position=nodes.PX_Slot.global_position+Vector3(0,.12,0)
 elif _is_axis(active):
  dragged=true;nodes[active].basis=start_basis.rotated(Vector3.RIGHT,.36*delta)
 _redraw()
func _gui_input(e:InputEvent):
 if not ready_model or locked:return
 if e is InputEventMouseMotion:
  if not keyboard:_move(e.position)
  if active.is_empty():
   var n=_nearest(e.position)
   if not n.is_empty():selected=controls.find(n);_redraw()
  accept_event();return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.pressed:grab_focus();_begin(_nearest(e.position),e.position,false)
  elif not active.is_empty() and not keyboard:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenTouch:
  if e.pressed:grab_focus();_begin(_nearest(e.position),e.position,false)
  elif not active.is_empty() and not keyboard:_move(e.position);_release(e.position,false)
  accept_event();return
 if e is InputEventScreenDrag and not active.is_empty() and not keyboard:_move(e.position);accept_event();return
 if e.is_action_pressed("ui_cancel"):
  if not active.is_empty():_restore_active()
  else:dismissed.emit()
  accept_event();return
 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down"):
  var d=-1 if e.is_action_pressed("ui_left") or e.is_action_pressed("ui_up") else 1
  if keyboard and not active.is_empty():_key_move(d)
  elif active.is_empty():
   for i in range(controls.size()):
    selected=posmod(selected+d,controls.size())
    if _allowed(controls[selected]):break
   _redraw()
  accept_event();return
 if e.is_action_pressed("ui_accept"):
  if active.is_empty():_begin(controls[selected],part_point(controls[selected]),true)
  elif keyboard:_release(slot_point() if _is_drag(active) else part_point(active),true)
  accept_event()
